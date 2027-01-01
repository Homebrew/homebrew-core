class Crit < Formula
  desc "Your feedback loop with the agent: review plans and code locally"
  homepage "https://crit.md/"
  url "https://github.com/tomasz-tomczyk/crit/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "54dbfb34de413abfa654949c6c9574b5cd5962ea09174adaff430f565c38c414"
  license "MIT"
  head "https://github.com/tomasz-tomczyk/crit.git", branch: "main"

  bottle do
    manifest_sha256 "04be1c5af52272bdbae2f3189631d76a92552be414932e5763c9fd7ac0855d96"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "97162efbad25f267e04c284c944ff0ad461695f03c8c6cd85b6daf03b21e2728"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "97162efbad25f267e04c284c944ff0ad461695f03c8c6cd85b6daf03b21e2728"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "97162efbad25f267e04c284c944ff0ad461695f03c8c6cd85b6daf03b21e2728"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "83071395e7b86855d3a0b8c9683fed32f66c1ea1d1220ca69d9d68d6806d3416"
    sha256 cellar: :any,                 x86_64_linux:      "5652d5c4badfdf59e934f6db3a76d3efa7cad2cf627327af68fe54456f9795f5"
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
