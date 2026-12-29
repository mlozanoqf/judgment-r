## ---- pmf-blockchain-block-03-helper ----
ledger_transfer <- function(tx, balances, miner) {
  required <- as.double(tx$amount) + tx$fee
  if (!all(is.finite(c(tx$amount, tx$fee, required))) ||
      tx$amount <= 0 || tx$fee < 0) {
    return(NULL)
  }

  parties <- c(as.character(tx$sender), as.character(tx$receiver),
               as.character(miner))
  wallets <- balances$wallet
  if (length(parties) != 3L || anyNA(parties) || any(!nzchar(parties)) ||
      !all(parties %in% wallets) || anyDuplicated(wallets)) {
    return(NULL)
  }

  accounts <- match(parties, wallets)
  funds <- balances$balance[accounts]
  if (!all(is.finite(funds)) || any(funds < 0) || funds[1L] < required) {
    return(NULL)
  }

  balances$balance[accounts[1L]] <- funds[1L] - required
  balances$balance[accounts[2L]] <- balances$balance[accounts[2L]] + tx$amount
  balances$balance[accounts[3L]] <- balances$balance[accounts[3L]] + tx$fee
  if (!all(is.finite(balances$balance[accounts]))) return(NULL)
  balances
}

## ---- pmf-blockchain-block-03-helper ----
apply_ledger_order <- function(pool, balances, miner = "Miner") {
  balances_after <- balances
  outcome <- pool |>
    mutate(required_balance = as.double(amount) + fee, status = "Rejected")

  for (k in seq_len(nrow(outcome))) {
    updated <- ledger_transfer(outcome[k, ], balances_after, miner)
    if (!is.null(updated)) {
      outcome$status[k] <- "Accepted"
      balances_after <- updated
    }
  }

  outcome
}

## ---- pmf-blockchain-ledger-trace-helper ----
# Trace the already computed decisions for display. The original settlement
# algorithm above remains authoritative; every decision is checked against it.
ledger_order_trace <- function(outcome, initial_balances) {
  orders <- c("tx_A processed first", "tx_B processed first")
  stopifnot(setequal(unique(outcome$ordering), orders))
  records <- list()
  for (scenario in seq_along(orders)) {
    rows <- outcome[outcome$ordering == orders[scenario], , drop = FALSE]
    state <- setNames(initial_balances$balance, initial_balances$wallet)
    for (i in seq_len(nrow(rows))) {
      tx <- rows[i, ]
      before <- state
      required <- tx$amount + tx$fee
      accepted <- unname(before[tx$sender]) >= required
      stopifnot(identical(tx$status == "Accepted", accepted),
                abs(tx$required_balance - required) < 1e-12)
      if (accepted) {
        state[tx$sender] <- state[tx$sender] - tx$amount - tx$fee
        state[tx$receiver] <- state[tx$receiver] + tx$amount
        state["Miner"] <- state["Miner"] + tx$fee
      } else stopifnot(identical(state, before))
      stopifnot(abs(sum(state) - sum(initial_balances$balance)) < 1e-10)
      records[[length(records) + 1L]] <- data.frame(
        scenario = scenario, ordering = orders[scenario], step = i,
        tx_id = tx$tx_id, sender = tx$sender, receiver = tx$receiver,
        amount = tx$amount, fee = tx$fee, required = required,
        before = unname(before[tx$sender]), status = tx$status,
        after = unname(state[tx$sender]),
        transferred = if (accepted) tx$amount else 0,
        fee_paid = if (accepted) tx$fee else 0,
        Alice = unname(state["Alice"]), Bob = unname(state["Bob"]),
        Carol = unname(state["Carol"]), Dave = unname(state["Dave"]),
        Miner = unname(state["Miner"]), total = sum(state),
        stringsAsFactors = FALSE)
    }
  }
  do.call(rbind, records)
}

## ---- pmf-blockchain-block-09-helper ----
hash_block <- function(block) {
  block$hash <- NULL
  digest(block, algo = "sha256")
}

## ---- pmf-blockchain-block-09-helper ----
create_block <- function(number, data, parent_hash = "0",
                         nonce = 0, timestamp = Sys.time()) {
  block <- list(
    number = number,
    timestamp = as.character(timestamp),
    data = data,
    parent_hash = parent_hash,
    nonce = nonce
  )
  block$hash <- hash_block(block)
  block
}

## ---- pmf-blockchain-block-10-helper ----
validate_chain <- function(chain) {
  for (i in seq_along(chain)) {
    block <- chain[[i]]
    declared_hash <- block$hash
    expected_hash <- hash_block(block)

    if (!identical(declared_hash, expected_hash)) {
      return(FALSE)
    }

    if (i == 1 && block$parent_hash != "0") {
      return(FALSE)
    }

    if (i > 1 && block$parent_hash != chain[[i - 1]]$hash) {
      return(FALSE)
    }
  }

  TRUE
}

## ---- pmf-blockchain-block-14-helper ----
proof_of_work <- function(block, difficulty) {
  target <- paste(rep("0", difficulty), collapse = "")
  nonce <- 0

  repeat {
    block$nonce <- nonce
    candidate_hash <- hash_block(block)

    if (substr(candidate_hash, 1, difficulty) == target) {
      return(list(nonce = nonce, hash = candidate_hash))
    }

    nonce <- nonce + 1
  }
}

## ---- pmf-blockchain-block-18-helper ----
select_for_block <- function(pool, balances, block_size = 3,
                             miner = "Miner") {
  ordered_pool <- arrange(pool, desc(fee))
  accepted <- ordered_pool[0, ]
  rejected <- ordered_pool[0, ]
  balances_after <- balances

  for (k in seq_len(nrow(ordered_pool))) {
    tx <- ordered_pool[k, ]

    if (nrow(accepted) >= block_size) {
      rejected <- bind_rows(rejected, tx)
      next
    }

    updated <- ledger_transfer(tx, balances_after, miner)
    if (!is.null(updated)) {
      accepted <- bind_rows(accepted, tx)
      balances_after <- updated
    } else {
      rejected <- bind_rows(rejected, tx)
    }
  }

  list(accepted = accepted, rejected = rejected, balances = balances_after)
}

## ---- pmf-blockchain-block-38-helper ----
transfer_tokens <- function(register, from, to, amount) {
  from_balance <- register$token_balance[register$holder == from]

  valid <- length(from_balance) == 1 &&
    from_balance >= amount &&
    amount > 0 &&
    to %in% register$holder

  if (!valid) {
    stop("Invalid token transfer")
  }

  register$token_balance[register$holder == from] <-
    register$token_balance[register$holder == from] - amount
  register$token_balance[register$holder == to] <-
    register$token_balance[register$holder == to] + amount

  register
}

# The transaction table uses automatic, consecutive row labels. R releases
# can store those labels and the names attribute in different orders.
block_transfers <- function(transfers) {
  stopifnot(identical(row.names(transfers), as.character(seq_len(nrow(transfers)))))
  meta <- attributes(transfers)
  attributes(transfers) <- c(list(row.names = .set_row_names(nrow(transfers))),
                             meta[names(meta) != "row.names"])
  transfers
}

# A serialized R message includes the writer version. Reuse the two input
# messages only when every field agrees. Student variations use the local R.
transaction_bytes <- function(transaction) {
  messages <- readRDS(file.path(res_input_dir, "demo-message-bytes.rds"))
  for (bytes in messages) {
    if (identical(unserialize(bytes), transaction)) return(bytes)
  }
  serialize(transaction, NULL, version = 3L)
}
