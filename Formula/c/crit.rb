class Crit < Formula
  desc "Your feedback loop with the agent: review plans and code locally"
  homepage "https://crit.md/"
  url "https://github.com/tomasz-tomczyk/crit/archive/refs/tags/v0.25.0.tar.gz"
  sha256 "417cbc67caf8d451a722c9f090e59968807f2235e39dc34f2bbec57122ac223f"
  license "MIT"
  head "https://github.com/tomasz-tomczyk/crit.git", branch: "main"

  bottle do
    manifest_sha256 "be92bd53e22bc2e2f35ea25eb3714a7eff4545a09876fc1e2af4aec809f74b5a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "14cd604bf153ad43cc46ed404505c98ded079ef456966b93f7cbee357371396a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "14cd604bf153ad43cc46ed404505c98ded079ef456966b93f7cbee357371396a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "14cd604bf153ad43cc46ed404505c98ded079ef456966b93f7cbee357371396a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f92cf605cbc4d65c1382824b473b1c54e6d50197edf236f6348c5e1c50781f7d"
    sha256 cellar: :any,                 x86_64_linux:      "269217b922c26287c0f7058b17dea391903ee8a06da4eb2c5e9c74bae44922fd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    build_date = time.iso8601[0, 10]
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=brew
      -X main.date=#{build_date}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/crit"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/crit --version")

    (testpath/"hello.md").write("# Hello\n")
    system bin/"crit", "comment", "-o", testpath, "hello.md:1", "looks good"

    assert_path_exists testpath/"reviews"
  end
end
