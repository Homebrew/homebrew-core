class Rhai < Formula
  desc "Embedded scripting language for Rust"
  homepage "https://rhai.rs/"
  url "https://static.crates.io/crates/rhai/rhai-1.28.0.crate"
  sha256 "3aa4688994398e7e4728b71be5b0f419b0e98c44fcf62316968268047cc8156d"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/rhaiscript/rhai.git", branch: "main"

  bottle do
    manifest_sha256 "65f8477259f70965c8e52c61d348dd1f829e24796a271270bb1083275359036a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1f31a4556434756806c03dac450e39cdadd5fdc5eb1484a5d6f0e01ffe546fd5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "07f7f06ca37280c021c174bb3ede452912df21cb5b0f2ca469015ba116572902"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4aae2bc6084beb135ba915664b5bbb85de89b68b4be054ed7ee35d7e293fd450"
    sha256 cellar: :any,                 arm64_linux:       "52b5fbeccb3c115a67085f8a1cbf06584a00fa90fa4955581b08d284f7b37d8f"
    sha256 cellar: :any,                 x86_64_linux:      "7c11f1e4dda2ad87f100b287c9e32d9e5c447413cb1a75d351639fcc5752c6a6"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "generate-lockfile" if build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"hello.rhai").write <<~RHAI
      print("Hello world!");
    RHAI

    (testpath/"fib.rhai").write <<~RHAI
      const TARGET = 28;
      const REPEAT = 5;
      const ANSWER = 317_811;

      fn fib(n) {
        if n < 2 {
            n
        } else {
          fib(n-1) + fib(n-2)
        }
      }

      let result;

      for n in 0..REPEAT {
          result = fib(TARGET);
      }

      print(`Fibonacci number #${TARGET} = ${result}`);

      if result != ANSWER {
          print(`The answer is WRONG! Should be ${ANSWER}!`);
      }
    RHAI

    assert_match "Hello world!", shell_output("#{bin}/rhai-run hello.rhai").chomp
    assert_match "Fibonacci number #28 = 317811", shell_output("#{bin}/rhai-run fib.rhai").chomp
  end
end
