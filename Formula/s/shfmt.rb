class Shfmt < Formula
  desc "Autoformat shell script source code"
  homepage "https://github.com/mvdan/sh"
  url "https://github.com/mvdan/sh/archive/refs/tags/v3.15.0.tar.gz"
  sha256 "ca93e26f8270722b2185245238e32a83a605334f51f3f76384d7e3cb19410f35"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/mvdan/sh.git", branch: "master"

  bottle do
    manifest_sha256 "e95acd3235515722a9e74235443515d354323c4bdd9ddcec5667b84621eb5d3b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1abfd7c3ef781c10c5f1bb787105ddfdd2ffd3643b285b2ed6cde6a210326924"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1abfd7c3ef781c10c5f1bb787105ddfdd2ffd3643b285b2ed6cde6a210326924"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1abfd7c3ef781c10c5f1bb787105ddfdd2ffd3643b285b2ed6cde6a210326924"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c66785c34670621e51edda28c5943c95fa441200adefcd048429597f82726843"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "52ad862164ace81ad756ba6cf326f2b691945e414135e694f1f1b33323eac8b0"
  end

  depends_on "go" => [:build, :no_linkage]
  depends_on "scdoc" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    inreplace "cmd/shfmt/main.go", "version = mod.Version", "version = \"#{version}\""
    system "go", "build", *std_go_args(ldflags: "-extldflags=-static"), "./cmd/shfmt"
    man1.mkpath
    system "scdoc < ./cmd/shfmt/shfmt.1.scd > #{man1}/shfmt.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/shfmt --version")

    (testpath/"test").write "\t\techo foo"
    system bin/"shfmt", testpath/"test"
  end
end
