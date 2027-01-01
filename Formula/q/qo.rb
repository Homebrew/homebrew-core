class Qo < Formula
  desc "Interactive minimalist TUI to query JSON, CSV, and TSV using SQL"
  homepage "https://github.com/kiki-ki/go-qo"
  url "https://github.com/kiki-ki/go-qo/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "e458f5619a627bc31f18ce2c20c23796b619f236c0ff9d933c4d804297ebe3dc"
  license "MIT"

  bottle do
    manifest_sha256 "11fce78cb7410ca49b06476809a2826186e4b1e2f54f246a8daae6629260845e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "38e98b4ba0d7770aa09ae6d4829a4a9351d3687f876cf836a3a7bc3714d4926c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "38e98b4ba0d7770aa09ae6d4829a4a9351d3687f876cf836a3a7bc3714d4926c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "38e98b4ba0d7770aa09ae6d4829a4a9351d3687f876cf836a3a7bc3714d4926c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c4074ad43a3c3c67906b64f00313e792f7842f232e30bd78784aa4026a6407cc"
    sha256 cellar: :any,                 x86_64_linux:      "c3b7ad3702dfc5507e7c59a16f22928d75eefefc548aab06a418ce93abaa6687"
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
