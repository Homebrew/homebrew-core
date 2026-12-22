class Crit < Formula
  desc "Your feedback loop with the agent: review plans and code locally"
  homepage "https://crit.md/"
  url "https://github.com/tomasz-tomczyk/crit/archive/refs/tags/v0.25.1.tar.gz"
  sha256 "414873976f1d91f4ef6041fae9030ca652d38f77a38acc09f90e81c1481cce4f"
  license "MIT"
  head "https://github.com/tomasz-tomczyk/crit.git", branch: "main"

  bottle do
    manifest_sha256 "1c24482a24fee1c49c8e9c3f0d2ec8ae3e57c6ab6f923a03066f9fe4e7047698"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d98fba03bc943231f5a208a8a65ec85797a00c94a8b9ab46bc3912def40492d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d98fba03bc943231f5a208a8a65ec85797a00c94a8b9ab46bc3912def40492d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d98fba03bc943231f5a208a8a65ec85797a00c94a8b9ab46bc3912def40492d2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b44319c3084f01dfe1216d29dc49c1f9bfc6b767a948418a3eae080014d9e74"
    sha256 cellar: :any,                 x86_64_linux:      "cc6d7f107364ac413cf9e66cf7d596aaf0b81c93054fe90d914aa6ae3aa971c0"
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
