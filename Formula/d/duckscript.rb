class Duckscript < Formula
  desc "Simple, extendable and embeddable scripting language"
  homepage "https://sagiegurari.github.io/duckscript"
  url "https://github.com/sagiegurari/duckscript/archive/refs/tags/0.13.1.tar.gz"
  sha256 "322b3798bd7e2b729328cbd0798b44fdef0e630a2c76deba433609e836eda2e6"
  license "Apache-2.0"
  head "https://github.com/sagiegurari/duckscript.git", branch: "master"

  bottle do
    manifest_sha256 "0bf46f39cbcc9fef529a75b30e2b7b9e9c1b95c648d429d8c5700be282423e67"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f4d49c5b02800d88d10793bb979280ef5df2891492aceb543294b7f9b034040d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb6a35e50985a9ffd8c5ac32bfc10c6bf5bf684b86fcf963d8461d127a3b80da"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e2b39c703fbce70aefe10380610c11f8d86374620cfadf84d8bd581f9143c06f"
    sha256 cellar: :any,                 arm64_linux:       "03942cb4d913710cbbfa25187a247978fbf9cc9ead348c331100bf59ac08a1e5"
    sha256 cellar: :any,                 x86_64_linux:      "fa0e62817b471c7f3c2ec7577edd32ae641cee4bc755fca4843090506db7131b"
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
