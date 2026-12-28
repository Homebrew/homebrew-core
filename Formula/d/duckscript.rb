class Duckscript < Formula
  desc "Simple, extendable and embeddable scripting language"
  homepage "https://sagiegurari.github.io/duckscript"
  url "https://github.com/sagiegurari/duckscript/archive/refs/tags/0.13.1.tar.gz"
  sha256 "322b3798bd7e2b729328cbd0798b44fdef0e630a2c76deba433609e836eda2e6"
  license "Apache-2.0"
  head "https://github.com/sagiegurari/duckscript.git", branch: "master"

  bottle do
    manifest_sha256 "c18791a120e7cf483d6bfc33e0638d1eb3c6e81c8e4f55c986d3b7bef9678614"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79b33d77fdafd7201b52b8b7e837f9f27e41234759e05e98da23bd2f2ef07970"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ed37d2fb09cfb893e64011d3c9f653890ba5c07fcc1f2b9dcdb31a81aa9e3ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80c557ef67687acdd61213e51f6e9e46025b3c3a0c93ab019cc294238cc89a18"
    sha256 cellar: :any,                 arm64_linux:       "f486a51c2cf63b9422a4c5f372d53181554a6d8375ae36d673a97e4e6f2204c2"
    sha256 cellar: :any,                 x86_64_linux:      "b81ad832ea0142a09dd8b50d3f00480c9153485dde03416d6b68ca96d779236b"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "openssl@4" # Uses Secure Transport on macOS
  end

  conflicts_with "duck", because: "both install `duck` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Replace tls-rustls with tls-native
    features = "tls-native"
    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "duckscript_cli", features:)
  end

  test do
    (testpath/"hello.ds").write <<~EOS
      out = set "Hello World"
      echo The out variable holds the value: ${out}
    EOS
    output = shell_output("#{bin}/duck hello.ds")
    assert_match "The out variable holds the value: Hello World", output
  end
end
