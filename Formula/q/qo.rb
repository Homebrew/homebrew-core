class Qo < Formula
  desc "Interactive minimalist TUI to query JSON, CSV, and TSV using SQL"
  homepage "https://github.com/kiki-ki/go-qo"
  url "https://github.com/kiki-ki/go-qo/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "6045bb0b800cadb4c3a10f46a3dc8c5581a5a5dc69b3638699d3b3ad0e7f6c70"
  license "MIT"

  bottle do
    manifest_sha256 "2adafdc9b7442f4e59cd1af6d710c052914812358e507b42b67aed54588d2b26"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82354620b9c4e3fc5dc6e756de2e28a512ac51d73a15a0c0b6528abfa437365b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82354620b9c4e3fc5dc6e756de2e28a512ac51d73a15a0c0b6528abfa437365b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82354620b9c4e3fc5dc6e756de2e28a512ac51d73a15a0c0b6528abfa437365b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3ee75d7d09f1e702956b67cb115ec63569f3fd18ec4e6228c1e56a5d74e093e6"
    sha256 cellar: :any,                 x86_64_linux:      "539e1263ffab7f931d3d7fc34f55e803e74710824628364c8f6f77df410fcb7a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/qo"
  end

  test do
    input = <<~CSV
      id,name,age,city
      1,Alice,30,Tokyo
      2,Bob,25,Osaka
      3,Carol,35,Kyoto
    CSV
    sql = "SELECT name FROM tmp WHERE city = 'Tokyo'"
    assert_match '"name": "Alice"', pipe_output("#{bin}/qo -i csv -q \"#{sql}\"", input)
  end
end
