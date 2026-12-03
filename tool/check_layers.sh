#!/bin/sh
# The layer rule. Run before every commit: it must print nothing.

# 1. package:http only in core/api and in *_repository.dart
grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart

# 2. no package:flutter/material in a model, a repository or core/api
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api

# grep returns 1 when it finds nothing, and nothing found is what we want
exit 0
