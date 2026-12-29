# Blockchain

The GitHub download excludes both demonstration keys. From the project
root, run `source("start.R")` and `import_book_inputs()`, then select the
complete book archive. Keep those files local. If you are already working
from the complete book archive, you can skip the import.

From the extracted companion-r root, in a fresh R session:

```sh
Rscript pmf-blockchain/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../support/results-runtime.R. The original models, parameters, seeds and
source sequence are retained. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

The two `data/demo-key-*.pem` files are fixed RSA keys generated for the example,
generated once by the original algorithm. They control no real wallet or
account and are deliberately available with the example. `demo-encryption.rds`
retains the first randomized ciphertext and its plaintext/public-key fingerprint.
OpenSSL uses operating-system randomness, so an R seed alone cannot reproduce
these bytes. The example still signs, verifies, rejects a changed message,
decrypts, and tests the recovered message with the original algorithms.

R includes its version in the serialized message. The two original byte
sequences in `data/demo-message-bytes.rds` keep the signature example
comparable across releases. The helper checks all transaction fields before
using either sequence. An edited transaction is serialized by the local R
installation. The candidate block uses consistent automatic row labels so a
change in data-frame attributes does not change the example.

The current chapter uses one two-attempt balance table for Alice, with the
opposite processing order explained briefly in the text. The calculation still
computes both independent orders from the initial balances. `required_balance`
is the amount plus fee required, including for a rejected request; rejected
requests transfer no value and pay no fee. `ledger_transfer()` applies the
same validation and settlement arithmetic to Alice's transactions and the
fee-priority block example. `ledger_order_trace()` retains its full before/after
checks. The block examples use actual object summaries and parent-hash validation.

The text example hashes literal UTF-8 bytes and retains the full original,
repeated and changed digests along with the number of changed bits. It also
hashes three candidate amounts and reports which digest matches the reference.
Block hashes still use R serialization. The proof-of-work illustration takes a
copy of block 2, changes the nonce and records observed evaluations alongside
the model expectations and the probability of exhausting the average number
of evaluations before finding a proof. The later mined transaction batch
remains a separate run.
