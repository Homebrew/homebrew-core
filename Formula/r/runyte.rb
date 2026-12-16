class Runyte < Formula
  desc "Terminal workspace built around a modal text editor"
  homepage "https://runyte.com"
  url "https://github.com/runyte/runyte/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "f5cefeb992f6ec144288d91c1b587435db917124c5d3679d888d975a14f4474a"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "cceb2a3c7178407030a2d8c574a58c773d4b2e4079b8b2c5ca7a92e6fc54f261"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "12bd9290c4476c87c68dc99d0083c596c9fdaae370cce17632092aa831fd422e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "31a51b76dec9063e2a89bcf5353cd73ae6770bfa7a9d94eb91a161f4e5ca6057"
    sha256 cellar: :any,                 arm64_sequoia:     "512c2f980bcfda14aaca6c32a32d07e426fadc3a599acc959b5d8063d57d36dc"
    sha256 cellar: :any,                 arm64_linux:       "15a35056d6d8482c177ec09d7f6e6b3f731959920a6ca77ff24701151ba54c5e"
    sha256 cellar: :any,                 x86_64_linux:      "04f44ffd78b14eaa5f3a2eb6e59ba1368db0fd20ade998f0b60ff672bce91eed"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite", since: :tahoe # requires sqlite3_set_clientdata

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args
    bin.install_symlink "runyte" => "runed"
  end

  test do
    (testpath/"test.yaml").write <<-EOS
      random
    EOS
    assert_match "Error: invalid YAML", shell_output("#{bin}/runyte --editor --config test.yaml 2>&1", 1)
  end
end
