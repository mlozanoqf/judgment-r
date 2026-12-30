# 7. Blockchain

Use `open_chapter(7)` for an editable copy. Use `start_chapter(7)` for the reference report in `output/blockchain/chapter.html`.

From the project folder, in a fresh R session:

```sh
Rscript chapters/blockchain/run.R
```

The complete calculation is in analysis.R; numerical helpers are in helpers.R
and ../../support/results-runtime.R. The original models, parameters, seeds and
source sequence are retained. Default execution reads frozen primary inputs.
The saved initial RNG state records the first reference execution; no seed
search or result selection is performed. Outputs include full-precision
results.rds, source table payloads, CSVs, figures and session-info.txt.
This package reproduces results, not the book.

Each run creates two temporary RSA key pairs in memory with OpenSSL.
Alice signs the transaction. Verification succeeds for Bob and fails when
the recipient changes to Carol. Bob recovers the original payment note.
The signature and ciphertext each occupy 256 bytes. Their contents and the
public keys vary on each run. The printed results stay the same. No private
key is read from disk or included in the report. Run the chapter with
`start_chapter(7)` from the project to isolate the demonstration in a fresh
process.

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
