class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.26.2.tar.gz"
  sha256 "bbbfe1445f3eb0b80eb14d52a21dbd6f56768eb408456f4869020944851f3013"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "0010e52f24e86b28583c7a9b387a3f10f3d7732fee416e364add263b7271002a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6ccfb1b2607fff2f66fe7fe68767bf90ff331ce34c19789ef3584c1046d6ffdf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6ccfb1b2607fff2f66fe7fe68767bf90ff331ce34c19789ef3584c1046d6ffdf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ccfb1b2607fff2f66fe7fe68767bf90ff331ce34c19789ef3584c1046d6ffdf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "48a21820069339d8e3a7e896e110175bd93aa2733b7aae921f3b4162e5ecac1e"
    sha256 cellar: :any,                 x86_64_linux:      "945aeb3c2c3302a4bd2cdef8ad247476d962ff98974e7bdfca502e8c29e4cf52"
  end

  depends_on "go" => :build

  conflicts_with "deja", because: "both install `deja` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"deja"), "./cmd/deja"

    generate_completions_from_executable(bin/"deja", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deja version")
    assert_match '"schema_version": 2', shell_output("#{bin}/deja doctor --json --offline")
    assert_match "no matches", shell_output("#{bin}/deja search nothing-is-indexed-here 2>&1")
  end
end
