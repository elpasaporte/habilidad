default:
    @just --list

# validate the marketplace and every plugin, as CI does
check:
    claude plugin validate .
    for p in plugins/*/; do claude plugin validate "$p"; done
