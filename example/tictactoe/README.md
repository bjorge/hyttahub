# TicTacToe Example

A two-player tic-tac-toe on shared sites, playable against another person or
a bot. It is the worked example for hyttahub's optimistic play.

## What it demonstrates

-   **One rule handler for replay and prediction.** `tictactoeHandleEvent`
    (`lib/app_blocs/app_replay.dart`) applies a move, and enforces turn
    order. The replay and `TicTacToeAdapter.predict` both call it, so a
    predicted move and its replayed echo cannot disagree.
-   **Optimistic play.** `AppOptimisticBloc` (`lib/app_blocs/app_optimistic_bloc.dart`)
    extends `BaseOptimisticBloc`. The board renders only its effective
    state, submits moves through it, and shows `SyncStatusIndicator` and a
    rollback snackbar.
-   **Inactivity timer.** `lib/app_blocs/turn_timer_binder.dart` turns the
    game's turn into `InactivityTimerBloc` input. When the timer expires,
    the waiting player can claim the win (`ClaimTimeoutWin`). The adapter's
    policy makes claims `awaitEcho`, since a claim may lose a race with the
    opponent's move. In debug builds, the site settings menu has a toggle
    for short durations (5 s / 5 s / 10 s), which shows how an app sets its
    own.
-   **A bot** (`lib/app_blocs/tictactoe_bot.dart`) that submits through the
    optimistic bloc with `awaitEcho: true`, so its moves appear only once
    confirmed.
-   **Wiring.** `OptimisticReplayScope` in the site shell route
    (`lib/routers/app_routes.dart`) provides the replay, optimistic and
    timer blocs for the open site.

## Running

```sh
cd example/tictactoe
flutter run -d chrome
```

For PocketBase, start the emulator first (see
`packages/hyttahub_pocketbase/tool/pocketbase_emulator/README`).

## Tests

```sh
flutter test
```

They cover:
- the rules, including rejected moves and timeout claims;
- the adapter and the timer rules;
- in-memory end-to-end games against a person and against the bot, and a
  failed write that rolls back.
