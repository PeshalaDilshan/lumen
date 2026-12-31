import Link from 'next/link';

export default function HomePage() {
  return (
    <main className="mx-auto flex min-h-screen max-w-5xl flex-col justify-center px-6 py-24">
      <p className="mb-5 text-sm tracking-[0.2em] text-zinc-400">FLUTTER NATIVE DESIGN SYSTEM</p>
      <h1 className="max-w-3xl text-5xl font-semibold tracking-tight sm:text-7xl">Build with clarity.</h1>
      <p className="mt-7 max-w-2xl text-lg leading-8 text-zinc-400">
        Accessible, composable Flutter components with a considered visual language and seven built-in styles.
      </p>
      <div className="mt-9 flex flex-wrap gap-3">
        <code className="rounded-md border border-zinc-800 bg-zinc-900 px-4 py-3">flutter pub add lumen_flutter</code>
        <Link className="rounded-md bg-zinc-100 px-4 py-3 font-medium text-zinc-950" href="/docs/">Read the docs</Link>
      </div>
    </main>
  );
}
