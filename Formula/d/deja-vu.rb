class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.27.1.tar.gz"
  sha256 "4dd4b8b1a913a065b07db8b0bd1148d135ab822efc0e09ba8afd0627f27e9802"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "9169151472ef81e486a6d49f7bec16ebd484d766cea91493967c12eefcaf0a30"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b41532f80d8b6c4849a4a1d1eef8740dc9a8eca71d7e8b851615ce629e5f4393"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b41532f80d8b6c4849a4a1d1eef8740dc9a8eca71d7e8b851615ce629e5f4393"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b41532f80d8b6c4849a4a1d1eef8740dc9a8eca71d7e8b851615ce629e5f4393"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b7418aaa4807db6f9d8df048b0897ed5fcfd6c22e5afaa1cab0529d94e095f1d"
    sha256 cellar: :any,                 x86_64_linux:      "31300e52bf76c8709ee2dbd118464aed2e4c39a714256a0d0f4046dc6d386d74"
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
