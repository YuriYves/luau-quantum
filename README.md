# Quantum

A buffer serializer for Roblox. Doesn't promise to *magically* make your data smaller or to be the fastest serializer around.

## Why

Every buffer serializer competes with the others, with benchmarks proving their points. When you read the code, they all share the same structure. So I always wondered, what makes one faster than another?
Nothing. The fastest serializer is the one you write by hand and you know what to write, read, how far the cursor/offset moves. This project doesn't try to beat that, because nothing could. It only takes away the ugly part.

## What it does

Simple. You know how your data look like, then just give the *answers* to your processor. Why do you want such a beautiful interface? Put yourself in your processor's shoes. You have control over the write, read function and the size of each packet. It follows them. Everything is precomputed, so nothing is worked out at runtime. It just processes.

What it automates is the work you would otherwise repeat if you were to write by hand. For example, creating and reallocating, pooling, moving the offset, flushing through RemoteEvent/UnreliableRemoteEvent. You keep the low level and the serializer only removes the repetition.

## What it doesn't do

This serializer isn't safe, since it wasn't made for this purpose. It serializes data and nothing else. Validation, limits and trust are the programmer's job.

It isn't friendly either. There is no pretty interface like some serializers you see around, and no usage section. If you can read the code, you can use it. It's built with D-OD and SoA, but it's small enough to read in one sitting.

## Extending

The structure is simple, so extending it is too. Anything beyond serializing, such as other modes, remote function, safety layers or helpers, belongs in an extension and not in the core.

## Status

This was published mostly to keep it on record. Use it if you want. I plan to develop a transpiler to automate the bit-field.
