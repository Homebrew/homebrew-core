class CargoZigbuild < Formula
  desc "Compile Cargo project with zig as linker"
  homepage "https://github.com/rust-cross/cargo-zigbuild"
  url "https://github.com/rust-cross/cargo-zigbuild/archive/refs/tags/v0.25.1.tar.gz"
  sha256 "e44b24c2b1e964af9ffa26608d854e1dd4e992a3ed97e36bfc2c6e101f6aafae"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rust-cross/cargo-zigbuild.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "bbe5fe55d8cd66884be8c6271711223d40a93f00cf1c6efa18dfec8cc63f28a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb66307cbf2f6606475282166ab65b414ab1fb00f4af3d8b3ebb3ab55ed1b4a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7207fc2e8674a04125387e3cb361dfa0d85223f0fe5889c0be056ad3b9e8d5cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b036ddb25a2a24f118d8f623a267d42981fcfc9f08d1ba693442fac0820bf4be"
    sha256 cellar: :any,                 arm64_linux:       "6575ef8fe917c322bf37c869171c0129336f5807ffd43e92efb64796279380a8"
    sha256 cellar: :any,                 x86_64_linux:      "4877b90d106f7a42e846676156a0b0fd412627683b25bf196f9db2fbde2ca7a6"
  end

  depends_on "rust" => :build
  depends_on "rustup" => :test
  depends_on "zig"

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Remove errant CPATH environment variable for `cargo zigbuild` test
    # https://github.com/ziglang/zig/issues/10377
    ENV.delete "CPATH"
    ENV.delete "RUSTFLAGS"

    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"
    system "rustup", "target", "add", "aarch64-unknown-linux-gnu"

    system "cargo", "new", "hello_world", "--bin"
    cd "hello_world" do
      system "cargo", "zigbuild", "--target", "aarch64-unknown-linux-gnu"
    end
  end
end
