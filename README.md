# Quantum

A buffer serializer for Roblox.

It doesn't promise to *magically* make your data smaller or to be the fastest serializer around.

## Why

Every buffer serializer competes with the others, with benchmarks proving their points. When you read the code, they all share the same structure.

So I always wondered, what makes one faster than another?

Nothing. The fastest serializer is the one you write by hand (hardcode) and you know what to write, read, how far the cursor/offset moves. This project doesn't try to beat that, because nothing could. It only takes away the ugly part.

## What it does

Simple, you know how your data look like, then just give the *answers* to your processor. Why do you want such a beautiful interface? Put yourself in your processor's shoes.
You have control over the write, read function and the size of each packet. It follows them and everything is precomputed, so nothing is worked out at runtime as it just processes.

What it automates is the work you would otherwise repeat if you were to write by hand. For example, creating and reallocating, pooling, moving the offset, flushing through RemoteEvent/UnreliableRemoteEvent. You keep the low level and the serializer only removes the repetition.

## What it does not do

This serializer isn't safe, and wasn't made for this purpose. All it does is serialize data. Validation, limits and trust are *left as an exercise* for the programmer.

It isn't friendly either. There is no pretty interface like some serializers you see around, and no usage section. If you can read the code, you can use it. It's built with Data-Oriented Design and Structure of Arrays, but it is small enough to read in one sitting.

## What makes it unique

Nothing. I've seen a couple serializers with sophisticated *uniqueness* features, such as delta compression or some kind of bit-field compression for their boolean types. I wouldn't put them in this serializer because that's stupid and would add unnecessary bloat (complexity) to the code, ruining the whole cute little part of the code.

Besides, you might notice some things in the code that may seem contradictory, but they're there for design to reduce processing time. Why create a thread for the function that activates the listeners? It's kind of obvious, so the loop doesn't break if a function throws an error, although if one of them throws an error, all the others will stop. A quick solution is to manually create threads in the loop (you could remove the main thread, although if you have the main thread, it offloads the overhead without paying for it inside the loop).

I like simple things, perhaps unnecessarily simple things, this serializer has nothing special or unique about it, not even glitter to make it shine in a showcase (benchmarks). It's just a core that would simplify some grunt work. I should say that if anyone is going to use this, they shouldn't do so because they think this serializer is faster than the others. In fact, its very existence is meant to show just how nonsensical that is. If you want something fast, then you have to pay the price of having something fast, and usually the price you have to pay is having code full of lines, hardcoded and ugly. We programmers hate ugly code, so we create a little abstraction, which is the reason I made Quantum rather than being a *lightweight fastest lightspeed cosmically brightest glittery serializer*.

## Extending

The structure is simple, so extending it is too. Anything beyond serializing, such as other modes, remote function, safety layers or helpers, belongs in an extension and not in the core.

## Status

This was published mostly to keep it on record. Use it if you want. I plan to develop a transpiler to automate the bit-field.
