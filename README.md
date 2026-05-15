
# Why?
To be frank, this is a madman's take on state machines.
Not only does it void the idea that a machine only exists in one specific state at a time, but also the idea that transitions to other states are strictly based on predefined inputs or events.
Transitions happen when you want them, and multiple states can run simultaneously.

If that sounds like chaos, let me explain why it isn't. There are three rules which provide some semblance:

- Transitions are strict
- Only states along the same branch may run in parallel
- Communication between `machine -> state` and `state -> state` is explicit

Two siblings may never run in parallel and you can only make predictable transitions.
You still get structure, and you don't need to fight your state machine to get it.

## Less boilerplate
Traditional FSMs (and HSMs too, albeit less so) come with boilerplate code you must repeat in every state. Since states on the same branch run in parallel nearly all of the boilerplate is gone.

## Parallel behaviors that are actually easy to reason about
Let's say you're in an `Idle` state, one would only assume that you're also `Grounded`. So your current state is `Grounded > Idle`.

Then you fall off a ledge. Is it the job of `Idle` to handle when the player is no longer grounded? Is it the job of `Walking`? `Running`? `Crouching`? All of the above???

Well, to be lazy, no. Your `Grounded` state handles when you aren't grounded anymore. You might assume this is obvious, and it is, but state machines in their strictness tend to lose this reasoning.
So yes, the states are running in parallel, but that doesn't mean you have to run your brain in separate ways just to wrap your head around it.

## Don't ditch your Godot knowledge
Unlike every other state machine addon, LazyState doesn't force you to stop using your virtual methods. Your built-in `_process`, `_physics_process`, and all your `_input` variants work exactly as you'd expect; they just run when that state is active.
The only new virtual methods added are `_enter` and `_exit`.
