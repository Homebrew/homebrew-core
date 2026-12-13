class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.18.1.tar.gz"
  sha256 "3ec6d6b4368fce92d93a627f2a1e8cef6d6fc1fb33452189673d13431757e1f9"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "d85fcb63e0897bdf3ce5b90fb5f8c7388c62a67fd3e4fd5675adafa047b19cc8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "15ac88e4afb41bec9842992ef24188b4d0103190837551b9e1e7955f209cb2f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1be37183d0f12021cf1565ff0e25a90681e5f2d7341281e15fd9ebbf2f62c2b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f2b99450dbc622ccdcb709c966c27d3c4cff58423c133b0e95ddceb4c3ae389"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "43fb8ca46471e368cddaf1423d822e826ea084b2a444827d06e9118e5d12e6d3"
    sha256 cellar: :any,                 x86_64_linux:      "3731c9df02eb004ebae07ba07843afbb26ec54b73e93bb6c841f846270486050"
  end

  depends_on "go" => :build

  conflicts_with "asccli", because: "both install `asc` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"asc", "completion", "--shell")
  end

  test do
    system bin/"asc", "init", "--path", testpath/"ASC.md", "--link=false"
    assert_path_exists testpath/"ASC.md"
    assert_match "asc cli reference", (testpath/"ASC.md").read
    assert_match version.to_s, shell_output("#{bin}/asc version")
  end
end
