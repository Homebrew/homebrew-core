class Jaq < Formula
  desc "JQ clone focussed on correctness, speed, and simplicity"
  homepage "https://github.com/01mf02/jaq"
  url "https://github.com/01mf02/jaq/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "f2a6168b05da2bf512d3da51f64cf6f087acbfbed00ca968bc80b908e4a88259"
  license "MIT"
  head "https://github.com/01mf02/jaq.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b30a0f3dd42e1d6a766bfadf1128221a0a49b9d0152865cf7854d07b24ca1a9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a2545f0e56390e99c18bf0b1a3248eb056ffa693a5787c4ff3022beadf23d2e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "58a5337ec8efcc5e9fb79d3f69c1c431358e0b3187fb1fdde2fc1652f178b898"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a97d35c0d3fec998311763ac9fa1f7c803243cb3f89558fbc952912193e5f4c2"
    sha256 cellar: :any,                 arm64_linux:       "c20f424f44db2369429ce450ec33f5ee0af446ee55dd2b2d83d65cd35fef1145"
    sha256 cellar: :any,                 x86_64_linux:      "3695d00c1d1108843fd6a130f3b61b947b423dbc3d0c390606a4168dd4514a3f"
  end

  depends_on "rust" => :build

  conflicts_with "json2tsv", because: "both install `jaq` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "jaq")
  end

  test do
    assert_match "1", pipe_output("#{bin}/jaq '.a'", '{"a": 1, "b": 2}', 0)
    assert_match "2.5", pipe_output("#{bin}/jaq -s 'add / length'", "1 2 3 4", 0)
  end
end
