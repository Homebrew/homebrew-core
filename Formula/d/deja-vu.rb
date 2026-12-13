class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.25.6.tar.gz"
  sha256 "a8620dc24f169a36cfb450fabcc534aa557c3163a7366b368a40cbb677ec6170"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "4bcee160712bb8285d02979e39f16c8de96f9b132044fe514fb95744d7397bf1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82b63ec7e61163323e6d20a10d650a98594108dcd580200fb0caee6c0a93c65c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82b63ec7e61163323e6d20a10d650a98594108dcd580200fb0caee6c0a93c65c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "82b63ec7e61163323e6d20a10d650a98594108dcd580200fb0caee6c0a93c65c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1362d72e44d5602123212e20727aff69607bd4adf399905cfdcc283aa3b756fd"
    sha256 cellar: :any,                 x86_64_linux:      "e245f6ef03b5192472651477441605eedeb1199cf68985106c06612f082362cc"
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
