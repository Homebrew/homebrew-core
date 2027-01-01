class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.27.0.tar.gz"
  sha256 "980487ea0c936e3f4660a666cb2bf6c844c62ffceee19b190fc735982c7ad37b"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "5e5301c8215dfcd2db46a37568c0381c75030cb6af00d6a02ce95039788460e4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9200a540cf03647901e60cc3bcaf17a60aff5c9fcbe1ba95d8bbe1609477c212"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b49b673eb475bfd97e436d68bde14e56db5e3612629bf859950f75d45eb75790"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1ba6a808d0bd5a1b6235c5088a9737e19e6f0c242d9ae59fd6ad592aa654d4cc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "56208f287ee6287881ea95ae7a141bc9eb4db05c09ccbac4610fb9447a130fb7"
    sha256 cellar: :any,                 x86_64_linux:      "28d25258d2ebc57cf6a9b5f71edcdcd7735cd7ee0b87fca1eccb73bcfbc0abae"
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
