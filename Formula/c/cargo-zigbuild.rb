class CargoZigbuild < Formula
  desc "Compile Cargo project with zig as linker"
  homepage "https://github.com/rust-cross/cargo-zigbuild"
  url "https://github.com/rust-cross/cargo-zigbuild/archive/refs/tags/v0.25.1.tar.gz"
  sha256 "e44b24c2b1e964af9ffa26608d854e1dd4e992a3ed97e36bfc2c6e101f6aafae"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rust-cross/cargo-zigbuild.git", branch: "main"

  bottle do
    manifest_sha256 "fff8bf305626101610d001af9a2a7b2d06378c63941fdc967c78d24ce2471f5a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f3704ffe09edd7b4c29b274dbb0539700693d7bbf6c29dba7e9e2eff69705f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4cbbc2b59ebc74d0fd8b6cc47795f7635365f3dd1b28bb2fa7121ecc83aa97ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5275b8758edaeb2aee77872553b3b5756f15ee1196311d6e5526d8a41e12dcd9"
    sha256 cellar: :any,                 arm64_linux:       "e78550a839b20c1fe5c34b7d2ff7dd2cea22a4d6ce251b039cdbcbb5b22ee3c5"
    sha256 cellar: :any,                 x86_64_linux:      "c61d8a988cace2644bd8d98d5b03792753e44c1e4689be0e6dcac38b9142cbf7"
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
