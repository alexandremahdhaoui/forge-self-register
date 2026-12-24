#!/bin/sh

# Copyright 2026 Alexandre Mahdhaoui
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -eu

# The canary: the toolchain's own test suite is the consumer gate. Red here
# means the candidate index never publishes: the stage does not advance,
# nothing mints, and consumers never see the state.
#
# The POC gate is forge-factory's unit stage: fast, and it exercises the
# tool every consumer of this register runs. The full bar is every
# toolchain member's test-all; run that where minutes are cheap.

ROOT="${1:-..}"

cd "$ROOT/forge-factory"
forge test run unit
