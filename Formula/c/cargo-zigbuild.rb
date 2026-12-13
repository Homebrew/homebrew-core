class CargoZigbuild < Formula
  desc "Compile Cargo project with zig as linker"
  homepage "https://github.com/rust-cross/cargo-zigbuild"
  url "https://github.com/rust-cross/cargo-zigbuild/archive/refs/tags/v0.25.0.tar.gz"
  sha256 "b77bc4ba86a8029a1a876c707e3bb1caeacf0e2670d0c96d8ac09f404a30dcad"
  license "MIT"
  head "https://github.com/rust-cross/cargo-zigbuild.git", branch: "main"

  bottle do
    manifest_sha256 "5a3811708bd2b1c1aff2614a17cfda9a873f6d9aac5dcd8e44a3540312bee55d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9058a011b67f02dbdd558fec4e61fb6aa82eed7aa1f433c183eba0da9a8b7a10"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3450d0780f7b7c9387099d06c5436922bfc95f077b5da02f6d8dc80767208bda"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "08813aaf5cb285614b73a852ba34ee3f96330fde1417618d22e6f6511bd87e37"
    sha256 cellar: :any,                 arm64_linux:       "2b164993832992b981d58c638c0a9adf6578a063583fc791f4c5a1b20867b6b0"
    sha256 cellar: :any,                 x86_64_linux:      "d65e7b14d7d30b37d02d0653719b5f9600c39089b713ebb55f812ba0bc5c3762"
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
