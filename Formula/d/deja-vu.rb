class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "feb3a0fa955526d2196a0fa6f9ffcf201d7241e778a35cf8a79de7b177288338"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "d8f07aae28637c21f0bc1e833afe283dc3adc7794fd109755017eb76bdeedba1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1948d68c4c886656ffdb164cd198007f128ddd14f9d231a351a4d4e3786d6c50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1948d68c4c886656ffdb164cd198007f128ddd14f9d231a351a4d4e3786d6c50"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1948d68c4c886656ffdb164cd198007f128ddd14f9d231a351a4d4e3786d6c50"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "50c764f7d93d91182e61f45c995934b2b1706008510fcf14eaf42433e4c2f381"
    sha256 cellar: :any,                 x86_64_linux:      "c14b545f7381d3ff0c1dee157a809f78875b15bc5045a7f65bde76f4ddacc119"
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
