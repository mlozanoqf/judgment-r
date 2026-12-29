## ---- pmf-blockchain-block-02 ----
res_current_block <- "pmf-blockchain-block-02"
balances <- tibble(
  wallet = c("Alice", "Bob", "Carol", "Dave", "Miner"),
  balance = c(100, 35, 15, 5, 0)
)
res_capture("pmf-blockchain-block-02-output-02", {
balances

})

## ---- pmf-blockchain-block-03 ----
res_current_block <- "pmf-blockchain-block-03"
double_spend_attempt <- tibble(
  tx_id = c("tx_A", "tx_B"),
  sender = c("Alice", "Alice"),
  receiver = c("Bob", "Carol"),
  amount = c(70, 70),
  fee = c(0.20, 0.40)
)
double_spend_outcome <- bind_rows(
  apply_ledger_order(double_spend_attempt, balances) |>
    mutate(ordering = "tx_A processed first"),
  apply_ledger_order(arrange(double_spend_attempt, desc(fee)), balances) |>
    mutate(ordering = "tx_B processed first")
)
res_capture("pmf-blockchain-block-03-output-06", {
double_spend_outcome

})

## ---- pmf-blockchain-block-06 ----
res_current_block <- "pmf-blockchain-block-06"
block <- list(
  number = 1,
  timestamp = "2026-01-01 09:00:00",
  data = "Alice pays Bob 10",
  parent_hash = "0",
  nonce = 0
)
res_capture("pmf-blockchain-block-06-output-02", {
tibble(
  field = names(block),
  value = vapply(block, as.character, character(1))
)

})

## ---- pmf-blockchain-block-07 ----
res_current_block <- "pmf-blockchain-block-07"
payment_message <- "Alice pays Bob 10"
sha256_text <- function(message) {
  bytes <- charToRaw(enc2utf8(message))
  digest(bytes, algo = "sha256", serialize = FALSE)
}
hash_example <- sha256_text(payment_message)
res_capture("pmf-blockchain-block-07-output-digest", {
hash_example

})

## ---- pmf-blockchain-block-08 ----
res_current_block <- "pmf-blockchain-block-08"
hash_repeat <- sha256_text(payment_message)
same_hash <- identical(hash_example, hash_repeat)
hash_changed <- sha256_text("Alice pays Bob 11")
hex_digits <- function(hash) {
  strtoi(strsplit(hash, "", fixed = TRUE)[[1]], base = 16L)
}
digit_xor <- bitwXor(hex_digits(hash_example), hex_digits(hash_changed))
bit_columns <- matrix(as.integer(intToBits(digit_xor)), nrow = 32L)
bits_changed <- sum(bit_columns[1:4, ])
res_capture("pmf-blockchain-block-08-output-digest", {
hash_changed

})

## ---- pmf-blockchain-hash-candidates ----
res_current_block <- "pmf-blockchain-hash-candidates"
candidate_amounts <- c(10L, 20L, 30L)
candidate_messages <- sprintf("Alice pays Bob %d", candidate_amounts)
candidate_hashes <- vapply(candidate_messages, sha256_text, character(1),
                           USE.NAMES = FALSE)
candidate_matches <- setNames(candidate_hashes == hash_example, candidate_amounts)
res_capture("pmf-blockchain-hash-candidates-output-01", {
candidate_matches

})

## ---- pmf-blockchain-block-09 ----
res_current_block <- "pmf-blockchain-block-09"
block1 <- create_block(
  number = 1,
  data = "Genesis block",
  parent_hash = "0",
  timestamp = "2026-01-01 09:00:00"
)
block2 <- create_block(
  number = 2,
  data = payment_message,
  parent_hash = block1$hash,
  timestamp = "2026-01-01 09:01:00"
)
block3 <- create_block(
  number = 3,
  data = "Bob pays Carol 5",
  parent_hash = block2$hash,
  timestamp = "2026-01-01 09:02:00"
)
chain <- list(block1, block2, block3)
chain_summary <- tibble(
  block = vapply(chain, function(x) x$number, numeric(1)),
  data = vapply(chain, function(x) x$data, character(1)),
  parent_hash = vapply(chain, function(x) substr(x$parent_hash, 1, 12),
                       character(1)),
  block_hash = vapply(chain, function(x) substr(x$hash, 1, 12),
                      character(1))
)
res_capture("pmf-blockchain-block-09-output-14", {
chain_summary

})

## ---- pmf-blockchain-block-10 ----
res_current_block <- "pmf-blockchain-block-10"
tampered_chain <- chain
tampered_chain[[2]]$data <- "Alice pays Bob 100"
changed_block2 <- tampered_chain[[2]]
tampered_rehashed <- tampered_chain
tampered_rehashed[[2]]$hash <- hash_block(tampered_rehashed[[2]])
rehashed_block2 <- tampered_rehashed[[2]]
chain_valid <- vapply(list(chain, tampered_chain, tampered_rehashed),
                      validate_chain, logical(1))
recorded_hashes <- c(block2$hash, block2$parent_hash, changed_block2$hash,
                     rehashed_block2$hash, tampered_rehashed[[3]]$parent_hash)
expected_hashes <- c(hash_block(block2), block1$hash, hash_block(changed_block2),
                     hash_block(rehashed_block2), rehashed_block2$hash)
res_capture("pmf-blockchain-block-10-output-02", {
tibble(
  case = c("Original", "Original", "Amount changed", "Rehashed", "Rehashed"),
  check = c("Block 2 hash", "Block 2 parent", "Block 2 hash",
            "Block 2 hash", "Block 3 parent"),
  recorded = substr(recorded_hashes, 1, 12),
  expected = substr(expected_hashes, 1, 12),
  match = recorded_hashes == expected_hashes
)

})

## ---- pmf-blockchain-block-14 ----
res_current_block <- "pmf-blockchain-block-14"
pow_block <- block2
pow_block$hash <- NULL
pow_difficulty <- 2L
pow_result_example <- proof_of_work(pow_block, difficulty = pow_difficulty)

## ---- pmf-blockchain-block-15 ----
res_current_block <- "pmf-blockchain-block-15"
difficulty_table <- tibble(difficulty = 1:4) |>
  rowwise() |>
  mutate(nonce = proof_of_work(pow_block, difficulty)$nonce) |>
  ungroup() |>
  mutate(attempts = nonce + 1L, expected_attempts = 16^difficulty)
res_capture("pmf-blockchain-block-15-output-02", {
difficulty_table

})

## ---- pmf-blockchain-pow-wait ----
res_current_block <- "pmf-blockchain-pow-wait"
pow_mean_attempts <- difficulty_table$expected_attempts[
  difficulty_table$difficulty == pow_difficulty
]
pow_success_probability <- 1 / pow_mean_attempts
pow_no_success <- (1 - pow_success_probability)^pow_mean_attempts

## ---- fig-pmf-blockchain-pow-difficulty ----
res_current_block <- "fig-pmf-blockchain-pow-difficulty"
res_plot_begin("fig-pmf-blockchain-pow-difficulty")
res_plot_observed <- withVisible({
ggplot(difficulty_table, aes(x = difficulty, y = attempts)) +
  geom_line(color = "#7B241C", linewidth = 1) +
  geom_point(color = "#C0392B", size = 3) +
  scale_x_continuous(breaks = difficulty_table$difficulty) +
  scale_y_log10(labels = scales::comma) +
  labs(x = "Required leading hexadecimal zeros", y = "Hash evaluations")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-pow-difficulty", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-blockchain-pow-verify ----
res_current_block <- "pmf-blockchain-pow-verify"
proved_block <- pow_block
proved_block$nonce <- pow_result_example$nonce
verified_hash <- hash_block(proved_block)
pow_valid <- startsWith(verified_hash, strrep("0", pow_difficulty))

## ---- pmf-blockchain-block-17 ----
res_current_block <- "pmf-blockchain-block-17"
pending_transactions <- tibble(
  tx_id = c("tx1", "tx2", "tx3", "tx4", "tx5"),
  sender = c("Alice", "Bob", "Carol", "Dave", "Alice"),
  receiver = c("Bob", "Carol", "Alice", "Bob", "Carol"),
  amount = c(25, 20, 12, 12, 70),
  fee = c(0.40, 0.15, 0.80, 0.30, 0.60)
)

## ---- pmf-blockchain-block-18 ----
res_current_block <- "pmf-blockchain-block-18"
block_selection <- select_for_block(
  pending_transactions,
  balances,
  block_size = 3,
  miner = "Miner"
)
block_decision <- bind_rows(
  mutate(block_selection$accepted, status = "Accepted"),
  mutate(block_selection$rejected, status = "Rejected")
) |>
  arrange(desc(fee))
res_capture("pmf-blockchain-block-18-output-06", {
block_decision

})
res_capture("pmf-blockchain-block-18-output-07", {
block_selection$balances

})

## ---- fig-pmf-blockchain-fee-ranking ----
res_current_block <- "fig-pmf-blockchain-fee-ranking"
res_plot_begin("fig-pmf-blockchain-fee-ranking")
res_plot_observed <- withVisible({
fee_competition <- pending_transactions |>
  mutate(
    status = if_else(tx_id %in% block_selection$accepted$tx_id,
                     "Included in block", "Left out or invalid"),
    tx_id = reorder(tx_id, fee)
  )
ggplot(fee_competition, aes(x = tx_id, y = fee, fill = status)) +
  geom_col(width = 0.65) +
  coord_flip() +
  scale_fill_manual(values = c("Included in block" = "#2E86C1",
                               "Left out or invalid" = "#BFC9CA")) +
  labs(x = "Pending transaction", y = "Fee per transaction (ledger units)", fill = "")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-fee-ranking", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-blockchain-wallet-balances ----
res_current_block <- "fig-pmf-blockchain-wallet-balances"
res_plot_begin("fig-pmf-blockchain-wallet-balances")
res_plot_observed <- withVisible({
balance_plot <- bind_rows(
  mutate(balances, state = "Before block"),
  mutate(block_selection$balances, state = "After block")
)
ggplot(balance_plot, aes(x = wallet, y = balance, fill = state)) +
  geom_col(position = "dodge", width = 0.68) +
  scale_fill_manual(values = c("Before block" = "#2C7FB8",
                               "After block" = "#F39C12")) +
  labs(x = "Wallet", y = "Balance (ledger units)", fill = "")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-wallet-balances", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-blockchain-block-21 ----
res_current_block <- "pmf-blockchain-block-21"
fee_reward <- sum(block_selection$accepted$fee)

## ---- pmf-blockchain-block-22 ----
res_current_block <- "pmf-blockchain-block-22"
candidate_block <- list(
  number = 4,
  timestamp = "2026-01-01 09:03:00",
  data = block_transfers(block_selection$accepted),
  parent_hash = block3$hash
)
pow_result <- proof_of_work(candidate_block, difficulty = 2)
candidate_block$nonce <- pow_result$nonce
candidate_block$hash <- pow_result$hash
transaction_chain <- c(chain, list(candidate_block))
altered_transaction_chain <- transaction_chain
altered_transaction_chain[[4]]$data$amount[1] <- 250
changed_block4 <- altered_transaction_chain[[4]]
mined_block_summary <- tibble(
  case = c("Mined as recorded", "Amount changed"),
  recorded = substr(c(candidate_block$hash, changed_block4$hash), 1, 12),
  recomputed = substr(c(hash_block(candidate_block), hash_block(changed_block4)),
                      1, 12),
  chain_valid = c(validate_chain(transaction_chain),
                  validate_chain(altered_transaction_chain))
)
res_capture("pmf-blockchain-block-22-output-10", {
mined_block_summary

})

## ---- pmf-blockchain-block-24 ----
res_current_block <- "pmf-blockchain-block-24"
alice_key <- rsa_keygen(bits = 2048)
alice_public_key <- alice_key$pubkey
key_roles <- tibble(
  object = c("Private key", "Public key"),
  kept_secret = c(TRUE, FALSE),
  can_sign = c(TRUE, FALSE),
  can_verify = c(TRUE, TRUE),
  financial_role = c(
    "Controls spending authority",
    "Allows others to verify authorization"
  )
)
res_capture("pmf-blockchain-block-24-output-05", {
key_roles

})

## ---- pmf-blockchain-block-25 ----
res_current_block <- "pmf-blockchain-block-25"
signed_transaction <- list(
  sender = "Alice",
  receiver = "Bob",
  amount = 10,
  fee = 0.1
)
serialized_transaction <- transaction_bytes(signed_transaction)
transaction_digest <- sha256(serialized_transaction)
signature <- signature_create(serialized_transaction, sha256, key = alice_key)
res_capture("pmf-blockchain-block-25-output-06", {
tibble(
  object = c("Serialized transaction", "SHA-256 digest", "Digital signature"),
  bytes = c(length(serialized_transaction),
            length(transaction_digest),
            length(signature))
)

})

## ---- pmf-blockchain-block-26 ----
res_current_block <- "pmf-blockchain-block-26"
signature_valid <- signature_verify(
  serialized_transaction,
  signature,
  sha256,
  pubkey = alice_public_key
)
altered_signed_transaction <- list(
  sender = "Alice",
  receiver = "Carol",
  amount = 10,
  fee = 0.1
)
altered_serialized_transaction <- transaction_bytes(altered_signed_transaction)
altered_signature_valid <- tryCatch(
  signature_verify(
    altered_serialized_transaction,
    signature,
    sha256,
    pubkey = alice_public_key
  ),
  error = function(e) FALSE
)
res_capture("pmf-blockchain-block-26-output-02", {
tibble(
  receiver = c(signed_transaction$receiver, altered_signed_transaction$receiver),
  digest_prefix = substr(c(as.character(transaction_digest),
                           as.character(sha256(altered_serialized_transaction))),
                         1, 12),
  valid_signature = c(signature_valid, altered_signature_valid)
)

})

## ---- pmf-blockchain-block-28 ----
res_current_block <- "pmf-blockchain-block-28"
bob_key <- rsa_keygen(bits = 2048)
bob_public_key <- bob_key$pubkey
payment_note <- charToRaw("Alice pays Bob 10 with fee 0.1")
cipher_text <- rsa_encrypt(payment_note, bob_public_key)
recovered_note <- rsa_decrypt(cipher_text, bob_key)
recovered_matches <- identical(payment_note, recovered_note)
res_capture("pmf-blockchain-block-28-output-08", {
tibble(
  object = c("Plain message", "Encrypted message", "Recovered message"),
  bytes = c(length(payment_note), length(cipher_text), length(recovered_note)),
  readable = c(rawToChar(payment_note), "<cipher text>", rawToChar(recovered_note))
)

})

## ---- pmf-blockchain-block-30 ----
res_current_block <- "pmf-blockchain-block-30"
custody_scenarios <- tibble(
  scenario = c(
    "Self-custody",
    "Lost private key",
    "Stolen private key",
    "Exchange custody",
    "Two-of-three multisignature"
  ),
  who_can_sign = c(
    "The holder of the wallet key",
    "Nobody, if the key cannot be recovered",
    "The attacker",
    "The exchange or custodian",
    "Any two authorized key holders"
  ),
  main_financial_risk = c(
    "Operational mistakes by the owner",
    "Permanent loss of spending ability",
    "Unauthorized transfer",
    "Counterparty, legal, and operational failure",
    "Coordination failure or compromised signers"
  )
)
res_capture("pmf-blockchain-block-30-output-02", {
custody_scenarios

})

## ---- fig-pmf-blockchain-network-flow ----
res_current_block <- "fig-pmf-blockchain-network-flow"
res_plot_begin("fig-pmf-blockchain-network-flow")
res_plot_observed <- withVisible({
network_nodes <- tibble(
  id = c("wallet_a", "wallet_b", "wallet_c", "exchange",
         "relay_1", "relay_2", "full_1", "full_2", "full_3",
         "miner_1", "miner_2", "chain"),
  label = c("Wallet A", "Wallet B", "Wallet C", "Exchange\nnode",
            "Relay\nnode 1", "Relay\nnode 2", "Full\nnode 1",
            "Full\nnode 2", "Full\nnode 3", "Miner 1", "Miner 2",
            "Accepted\nchain"),
  type = c("Wallet", "Wallet", "Wallet", "Service",
           "Relay", "Relay", "Full node", "Full node", "Full node",
           "Miner", "Miner", "Ledger"),
  x = c(0.2, 0.6, 0.2, 0.9, 2.5, 3.0, 4.3, 4.6, 4.0, 6.0, 6.3, 7.9),
  y = c(3.4, 2.2, 1.0, 4.4, 3.2, 1.5, 4.0, 2.4, 0.8, 3.5, 1.4, 2.4)
)
network_edges <- tibble(
  from = c("wallet_a", "wallet_b", "wallet_c", "exchange",
           "exchange", "relay_1", "relay_1", "relay_1", "relay_2",
           "relay_2", "full_1", "full_2", "full_3", "full_1",
           "full_2", "full_3", "miner_1", "miner_2", "miner_1",
           "miner_2", "relay_2"),
  to = c("relay_1", "relay_1", "full_3", "relay_2",
         "full_2", "full_1", "full_2", "miner_1", "full_2",
         "miner_2", "relay_2", "relay_1", "relay_2", "chain",
         "chain", "chain", "full_1", "full_2", "chain",
         "chain", "full_3"),
  relation = c("Transaction relay", "Transaction relay",
               "Transaction relay", "Transaction relay",
               "Transaction relay", "Peer relay", "Peer relay",
               "Candidate block", "Peer relay", "Candidate block",
               "Peer relay", "Peer relay", "Peer relay",
               "Validation state", "Validation state",
               "Validation state", "Block relay", "Block relay",
               "Validation state", "Validation state", "Peer relay"),
  weight = c(1.0, 1.0, 0.7, 1.1, 0.8, 0.9, 1.0, 1.4, 0.9, 1.3,
             0.8, 0.8, 0.7, 1.2, 1.2, 1.0, 1.3, 1.3, 1.5, 1.5, 0.7)
)
network_graph <- igraph::graph_from_data_frame(
  d = network_edges,
  directed = TRUE,
  vertices = network_nodes
)
igraph::V(network_graph)$degree <- igraph::degree(network_graph, mode = "all")
network_tbl_graph <- tidygraph::as_tbl_graph(network_graph)
ggraph(
  network_tbl_graph,
  layout = "manual",
  x = igraph::V(network_graph)$x,
  y = igraph::V(network_graph)$y
) +
  geom_edge_link(
    aes(edge_width = weight, edge_colour = relation),
    arrow = grid::arrow(length = grid::unit(0.11, "inches")),
    end_cap = circle(7.5, "mm"),
    start_cap = circle(5, "mm"),
    alpha = 0.8
  ) +
  geom_node_point(
    aes(size = degree, fill = type),
    shape = 21, color = "white", stroke = 1.1
  ) +
  geom_node_text(
    aes(label = label),
    size = 2.8, lineheight = 0.9
  ) +
  scale_edge_width(range = c(0.35, 1.9), guide = "none") +
  scale_edge_colour_manual(values = c(
    "Transaction relay" = "#2874A6",
    "Peer relay" = "#566573",
    "Candidate block" = "#B03A2E",
    "Block relay" = "#196F3D",
    "Validation state" = "#B7950B"
  )) +
  scale_fill_manual(values = c(
    "Wallet" = "#D6EAF8",
    "Service" = "#FCF3CF",
    "Relay" = "#EAECEE",
    "Full node" = "#D5F5E3",
    "Miner" = "#FADBD8",
    "Ledger" = "#E8DAEF"
  )) +
  scale_size(range = c(8, 18), guide = "none") +
  coord_cartesian(xlim = c(-0.25, 8.3), ylim = c(0.35, 4.8),
                  expand = FALSE, clip = "off") +
  guides(
    edge_colour = guide_legend(title = "Message", nrow = 3, byrow = TRUE),
    fill = guide_legend(title = "Node type", nrow = 2, byrow = TRUE,
                        override.aes = list(size = 4.6, colour = "#566573",
                                            stroke = 0.45))
  ) +
  theme_void() +
  theme(
    legend.position = "bottom",
    legend.box = "vertical",
    plot.margin = margin(4, 6, 4, 6)
  )

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-network-flow", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-blockchain-utxo-transaction-network ----
res_current_block <- "fig-pmf-blockchain-utxo-transaction-network"
res_plot_begin("fig-pmf-blockchain-utxo-transaction-network")
res_plot_observed <- withVisible({
utxo_nodes <- tibble(
  name = c("coinbase", "miner", "exchange", "custodian", "alice", "bob",
           "merchant", "change_a", "cold_storage", "fee_pool"),
  label = c("Coinbase\nreward", "Miner", "Exchange\nhot wallet",
            "Custodian", "Alice\nwallet", "Bob\nwallet",
            "Merchant", "Change\naddress A", "Cold\nstorage",
            "Fee\npool"),
  type = c("Protocol", "Miner", "Custody", "Custody", "Wallet", "Wallet",
           "Merchant", "Change", "Storage", "Fees"),
  x = c(0.3, 1.6, 3.0, 4.4, 5.6, 5.6, 7.0, 7.0, 8.2, 3.0),
  y = c(2.9, 2.9, 2.1, 2.9, 3.4, 1.8, 2.7, 1.1, 1.6, 0.8)
)
utxo_edges <- tibble(
  from = c("coinbase", "miner", "miner", "exchange", "exchange",
           "exchange", "custodian", "alice", "alice", "bob", "bob",
           "merchant", "change_a", "exchange"),
  to = c("miner", "exchange", "fee_pool", "alice", "bob",
         "custodian", "exchange", "merchant", "change_a", "merchant",
         "fee_pool", "exchange", "cold_storage", "fee_pool"),
  btc = c(6.25, 2.40, 0.06, 1.25, 0.80, 1.10, 0.75,
          0.42, 0.81, 0.20, 0.02, 0.55, 0.60, 0.04),
  role = c("Block reward", "Distribution", "Fee", "Withdrawal",
           "Withdrawal", "Custody", "Rebalance", "Payment", "Change",
           "Payment", "Fee", "Settlement", "Savings", "Fee")
)
utxo_graph <- igraph::graph_from_data_frame(
  d = utxo_edges,
  directed = TRUE,
  vertices = utxo_nodes
)
igraph::V(utxo_graph)$in_value <- igraph::strength(
  utxo_graph,
  mode = "in",
  weights = igraph::E(utxo_graph)$btc
)
igraph::V(utxo_graph)$out_value <- igraph::strength(
  utxo_graph,
  mode = "out",
  weights = igraph::E(utxo_graph)$btc
)
igraph::V(utxo_graph)$total_value <-
  igraph::V(utxo_graph)$in_value + igraph::V(utxo_graph)$out_value
igraph::V(utxo_graph)$degree <- igraph::degree(utxo_graph, mode = "all")
utxo_tbl_graph <- tidygraph::as_tbl_graph(utxo_graph)
ggraph(
  utxo_tbl_graph,
  layout = "manual",
  x = igraph::V(utxo_graph)$x,
  y = igraph::V(utxo_graph)$y
) +
  geom_edge_link(
    aes(edge_width = btc, edge_colour = role),
    arrow = grid::arrow(length = grid::unit(0.12, "inches")),
    end_cap = circle(9.5, "mm"),
    start_cap = circle(5, "mm"),
    alpha = 0.82
  ) +
  geom_node_point(
    aes(size = total_value, fill = type),
    shape = 21, color = "white", stroke = 1.1
  ) +
  geom_node_text(
    aes(label = label),
    size = 2.75, lineheight = 0.86
  ) +
  scale_edge_width(range = c(0.35, 2.7), guide = "none") +
  scale_edge_colour_manual(values = c(
    "Block reward" = "#117A65",
    "Distribution" = "#2874A6",
    "Fee" = "#922B21",
    "Withdrawal" = "#7D3C98",
    "Custody" = "#CA6F1E",
    "Rebalance" = "#566573",
    "Payment" = "#1F618D",
    "Change" = "#85929E",
    "Settlement" = "#196F3D",
    "Savings" = "#B7950B"
  )) +
  scale_fill_manual(values = c(
    "Protocol" = "#D6EAF8",
    "Miner" = "#FADBD8",
    "Custody" = "#FDEBD0",
    "Wallet" = "#D5F5E3",
    "Merchant" = "#E8DAEF",
    "Change" = "#EAECEE",
    "Storage" = "#FCF3CF",
    "Fees" = "#F5B7B1"
  )) +
  scale_size(range = c(8, 22), guide = "none") +
  coord_cartesian(xlim = c(-0.2, 8.8), ylim = c(0.35, 3.75),
                  expand = FALSE, clip = "off") +
  guides(edge_colour = guide_legend(title = "Edge role"),
         fill = guide_legend(title = "Node type", nrow = 2, byrow = TRUE,
                             override.aes = list(size = 4.6, colour = "#566573",
                                                 stroke = 0.45))) +
  theme_void() +
  theme(
    legend.position = "bottom",
    legend.box = "vertical",
    plot.margin = margin(6, 6, 6, 6)
  )

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-utxo-transaction-network", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-blockchain-block-33 ----
res_current_block <- "pmf-blockchain-block-33"
network_node_summary <- igraph::as_data_frame(utxo_graph, what = "vertices") |>
  as_tibble() |>
  transmute(
    node = gsub("\n", " ", label),
    type,
    in_value = round(in_value, 2),
    out_value = round(out_value, 2),
    total_value = round(total_value, 2),
    degree
  ) |>
  arrange(desc(total_value))
res_capture("pmf-blockchain-block-33-output-02", {
network_node_summary

})

## ---- fig-pmf-blockchain-utxo-node-flow ----
res_current_block <- "fig-pmf-blockchain-utxo-node-flow"
res_plot_begin("fig-pmf-blockchain-utxo-node-flow")
res_plot_observed <- withVisible({
network_node_summary |>
  mutate(node = reorder(node, total_value)) |>
  ggplot(aes(x = node, y = total_value, fill = type)) +
  geom_col(width = 0.68) +
  coord_flip() +
  scale_fill_manual(values = c(
    "Protocol" = "#D6EAF8",
    "Miner" = "#FADBD8",
    "Custody" = "#FDEBD0",
    "Wallet" = "#D5F5E3",
    "Merchant" = "#E8DAEF",
    "Change" = "#EAECEE",
    "Storage" = "#FCF3CF",
    "Fees" = "#F5B7B1"
  )) +
  labs(x = "Node", y = "Incoming plus outgoing BTC", fill = "")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-utxo-node-flow", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-blockchain-confirmation-risk ----
res_current_block <- "fig-pmf-blockchain-confirmation-risk"
res_plot_begin("fig-pmf-blockchain-confirmation-risk")
res_plot_observed <- withVisible({
confirmation_grid <- as_tibble(expand.grid(
  confirmations = 1:10,
  attacker_share = c(0.10, 0.20, 0.30, 0.40)
)) |>
  mutate(
    catch_up_probability =
      (attacker_share / (1 - attacker_share))^confirmations,
    attacker_label = paste0("q = ",
                            scales::percent(attacker_share, accuracy = 1))
  )
ggplot(
  confirmation_grid,
  aes(x = confirmations, y = catch_up_probability, color = attacker_label)
) +
  geom_line(aes(linetype = attacker_label), linewidth = 0.9) +
  geom_point(size = 2) +
  scale_x_continuous(breaks = 1:10) +
  scale_y_log10(labels = scales::label_log()) +
  scale_linetype_manual(values = c("q = 10%" = "solid", "q = 20%" = "dashed",
                                   "q = 30%" = "dotdash", "q = 40%" = "longdash")) +
  labs(x = "Confirmations",
       y = "Catch-up probability (log scale)", color = "", linetype = "")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-confirmation-risk", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-blockchain-tokenization-layers ----
res_current_block <- "fig-pmf-blockchain-tokenization-layers"
res_plot_begin("fig-pmf-blockchain-tokenization-layers")
res_plot_observed <- withVisible({
token_layers <- tibble(
  id = c("asset", "legal", "issuer", "registry", "investors", "cashflow"),
  label = c("Underlying\nasset", "Legal\nclaim", "Issuer/\nservicer",
            "Token\nregistry", "Investors", "Cash-flow\nrule"),
  layer = c("Off-chain", "Off-chain", "Bridge",
            "On-chain", "Market", "Finance"),
  x = c(0.5, 1.9, 3.3, 4.7, 6.1, 7.5),
  y = c(1.5, 1.5, 1.5, 1.5, 1.5, 1.5)
)
card_half_width <- 0.56
token_edges <- tibble(
  from = c("asset", "legal", "issuer", "registry", "investors"),
  to = c("legal", "issuer", "registry", "investors", "cashflow")
) |>
  left_join(token_layers |> select(from = id, x, y), by = "from") |>
  rename(x_from = x, y_from = y) |>
  left_join(token_layers |> select(to = id, x, y), by = "to") |>
  rename(x_to = x, y_to = y) |>
  mutate(
    x_from_plot = x_from + card_half_width + 0.04,
    x_to_plot = x_to - card_half_width - 0.04
  )
ggplot() +
  geom_segment(
    data = token_edges,
    aes(x = x_from_plot, y = y_from, xend = x_to_plot, yend = y_to),
    arrow = grid::arrow(length = grid::unit(0.06, "inches"), type = "closed"),
    color = "#566573", linewidth = 0.55
  ) +
  geom_rect(
    data = token_layers,
    aes(xmin = x - card_half_width, xmax = x + card_half_width,
        ymin = y - 0.077, ymax = y + 0.077, fill = layer),
    color = "#A1AFBA", linewidth = 0.3
  ) +
  geom_text(
    data = token_layers,
    aes(x = x, y = y, label = label),
    size = 3.2, lineheight = 0.93
  ) +
  scale_fill_manual(values = c(
    "Off-chain" = "#D6EAF8",
    "Bridge" = "#FDEBD0",
    "On-chain" = "#D5F5E3",
    "Market" = "#E8DAEF",
    "Finance" = "#FCF3CF"
  )) +
  coord_cartesian(xlim = c(-0.18, 8.18), ylim = c(1.38, 1.62),
                  expand = FALSE) +
  guides(fill = "none") +
  theme_void() +
  theme(plot.margin = margin(4, 2, 4, 2))

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-tokenization-layers", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-blockchain-block-37 ----
res_current_block <- "pmf-blockchain-block-37"
token_metadata <- tibble(
  token = "POOL_A_TOKEN",
  underlying = "Hypothetical asset-pool participation",
  total_supply = 1000,
  unit_claim = "1 token = 0.1% of the pool cash-flow rule"
)
token_register <- tibble(
  holder = c("Issuer", "Investor_A", "Investor_B", "Investor_C"),
  token_balance = c(1000, 0, 0, 0)
)

## ---- pmf-blockchain-block-38 ----
res_current_block <- "pmf-blockchain-block-38"
token_register_after <- token_register |>
  transfer_tokens("Issuer", "Investor_A", 400) |>
  transfer_tokens("Issuer", "Investor_B", 350) |>
  transfer_tokens("Issuer", "Investor_C", 150) |>
  transfer_tokens("Investor_A", "Investor_C", 50)
res_capture("pmf-blockchain-block-38-output-04", {
token_register |>
  rename(initial = token_balance) |>
  left_join(rename(token_register_after, after = token_balance), by = "holder")

})

## ---- fig-pmf-blockchain-token-register ----
res_current_block <- "fig-pmf-blockchain-token-register"
res_plot_begin("fig-pmf-blockchain-token-register")
res_plot_observed <- withVisible({
token_plot <- bind_rows(
  mutate(token_register, state = "Initial register"),
  mutate(token_register_after, state = "After transfers")
)
ggplot(token_plot, aes(x = holder, y = token_balance, fill = state)) +
  geom_col(position = "dodge", width = 0.68) +
  scale_fill_manual(values = c("Initial register" = "#566573",
                               "After transfers" = "#27AE60")) +
  labs(x = "Holder", y = "Tokens held", fill = "")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-token-register", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-blockchain-block-40 ----
res_current_block <- "pmf-blockchain-block-40"
cash_flow <- 5000
cash_distribution <- token_register_after |>
  mutate(
    ownership = token_balance / sum(token_balance),
    cash_flow = ownership * cash_flow
  )
res_capture("pmf-blockchain-block-40-output-04", {
cash_distribution

})

## ---- pmf-blockchain-block-41 ----
res_current_block <- "pmf-blockchain-block-41"
cash_flow_scenarios <- as_tibble(expand.grid(
  year = 1:4,
  scenario = c("Downside", "Base", "Upside")
)) |>
  mutate(
    expected_cash_flow = case_when(
      scenario == "Downside" ~ c(3200, 3400, 3500, 3600)[year],
      scenario == "Base" ~ c(4500, 4750, 5000, 5250)[year],
      TRUE ~ c(5600, 6100, 6500, 6900)[year]
    ),
    discount_rate = case_when(
      scenario == "Downside" ~ 0.14,
      scenario == "Base" ~ 0.10,
      TRUE ~ 0.08
    ),
    present_value = expected_cash_flow / (1 + discount_rate)^year
  )
scenario_value <- cash_flow_scenarios |>
  group_by(scenario, discount_rate) |>
  summarise(pool_value = sum(present_value), .groups = "drop") |>
  mutate(value_per_token = pool_value / token_metadata$total_supply)
holder_token_value <- token_register_after |>
  tidyr::crossing(scenario_value) |>
  mutate(holder_value = token_balance * value_per_token) |>
  arrange(scenario, desc(holder_value))
res_capture("pmf-blockchain-block-41-output-06", {
scenario_value

})
res_capture("pmf-blockchain-block-41-output-07", {
holder_token_value |>
  select(holder, token_balance, scenario, holder_value) |>
  tidyr::pivot_wider(names_from = scenario, values_from = holder_value)

})

## ---- fig-pmf-blockchain-token-scenario-value ----
res_current_block <- "fig-pmf-blockchain-token-scenario-value"
res_plot_begin("fig-pmf-blockchain-token-scenario-value")
res_plot_observed <- withVisible({
holder_token_value |>
  mutate(holder = reorder(holder, holder_value)) |>
  ggplot(aes(x = holder, y = holder_value, fill = scenario)) +
  geom_col(position = "dodge", width = 0.68) +
  coord_flip() +
  scale_fill_manual(values = c(
    "Downside" = "#BFC9CA",
    "Base" = "#2E86C1",
    "Upside" = "#27AE60"
  )) +
  labs(x = "Holder", y = "Value of holding (currency units)", fill = "")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-token-scenario-value", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- pmf-blockchain-block-43 ----
res_current_block <- "pmf-blockchain-block-43"
privacy_events <- tibble(
  address = c("addr_A", "addr_A", "addr_A", "addr_B", "addr_B",
              "addr_C", "addr_D", "addr_D", "addr_E"),
  counterparty = c("exchange_1", "merchant_1", "merchant_2", "wallet_x",
                   "wallet_y", "exchange_1", "donation_page",
                   "exchange_1", "wallet_z"),
  amount = c(0.40, 0.08, 0.12, 0.55, 0.20, 1.10, 0.03, 0.07, 0.18),
  service_label = c(TRUE, FALSE, FALSE, FALSE, FALSE,
                    TRUE, TRUE, TRUE, FALSE)
)
privacy_summary <- privacy_events |>
  group_by(address) |>
  summarise(
    reuse = n(),
    counterparties = n_distinct(counterparty),
    labeled_service = as.integer(any(service_label)),
    observed_amount = sum(amount),
    exposure_score = reuse + counterparties + labeled_service,
    .groups = "drop"
  ) |>
  arrange(desc(exposure_score), desc(observed_amount))
res_capture("pmf-blockchain-block-43-output-04", {
privacy_summary

})

## ---- fig-pmf-blockchain-privacy-exposure ----
res_current_block <- "fig-pmf-blockchain-privacy-exposure"
res_plot_begin("fig-pmf-blockchain-privacy-exposure")
res_plot_observed <- withVisible({
privacy_summary |>
  mutate(
    address = reorder(address, exposure_score),
    service_status = if_else(labeled_service == 1,
                             "Linked to service", "Unlabeled")
  ) |>
  ggplot(aes(x = address, y = exposure_score, fill = service_status)) +
  geom_col(width = 0.68) +
  coord_flip() +
  scale_fill_manual(values = c("Linked to service" = "#B03A2E",
                               "Unlabeled" = "#7F8C8D")) +
  labs(x = "Address", y = "Exposure score", fill = "")

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-privacy-exposure", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value

## ---- fig-pmf-blockchain-blockchain-closing-map ----
res_current_block <- "fig-pmf-blockchain-blockchain-closing-map"
res_plot_begin("fig-pmf-blockchain-blockchain-closing-map")
res_plot_observed <- withVisible({
closing_nodes <- tibble(
  id = c("crypto", "ledger", "network", "incentives", "finance"),
  label = c("Cryptography\nhashes +\nsignatures",
            "Ledger\nblocks +\nregisters",
            "Network\nmempool +\nnodes",
            "Incentives\nfees +\nrewards",
            "Financial questions\nsettlement + custody\nvaluation + privacy"),
  layer = c("Mechanism", "Mechanism", "Mechanism", "Mechanism", "Finance"),
  x = c(0.7, 2.4, 4.1, 5.8, 7.7),
  y = c(1, 1, 1, 1, 1),
  half_width = c(rep(0.68, 4), 1.02)
)
closing_edges <- tibble(
  from_x = head(closing_nodes$x + closing_nodes$half_width, -1) + 0.04,
  to_x = tail(closing_nodes$x - closing_nodes$half_width, -1) - 0.04,
  y = 1
)
ggplot() +
  geom_segment(
    data = closing_edges,
    aes(x = from_x, xend = to_x, y = y, yend = y),
    arrow = grid::arrow(length = grid::unit(0.06, "inches"), type = "closed"),
    color = "#566573", linewidth = 0.55
  ) +
  geom_rect(
    data = closing_nodes,
    aes(xmin = x - half_width, xmax = x + half_width,
        ymin = y - 0.28, ymax = y + 0.28, fill = layer),
    color = "#A1AFBA", linewidth = 0.3
  ) +
  geom_text(
    data = closing_nodes,
    aes(x = x, y = y, label = label),
    size = 3.2, lineheight = 0.93
  ) +
  scale_fill_manual(values = c("Mechanism" = "#D6EAF8",
                               "Finance" = "#FDEBD0")) +
  coord_cartesian(xlim = c(-0.1, 8.84), ylim = c(0.60, 1.40),
                  expand = FALSE) +
  guides(fill = "none") +
  theme_void() +
  theme(plot.margin = margin(4, 2, 4, 2))

})
res_plot_value <- res_plot_observed$value
res_plot_display <- res_plot_end("fig-pmf-blockchain-blockchain-closing-map", res_plot_value)
if(inherits(res_plot_value,"htmlwidget"))res_plot_display else if(isTRUE(res_plot_observed$visible)&&!is.null(res_plot_value))res_plot_value
