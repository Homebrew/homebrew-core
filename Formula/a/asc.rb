class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.16.1.tar.gz"
  sha256 "7f9db81a2032a94d71bd37ce289f4ce607c535668633ced234d5b3b3c5f45cce"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "ade6aafbd8796ad2686c26255544d0f77fcbdb2b40d9269a243c4772e00babad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e79bc3a76139fd08b95b6d2ea97bd1100176bec3ec8d5b0095a679699a3ce81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "520401713a8f3255794a9abe49df054b391917a2d4933a4d7cbe51fedeb7ea04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b562132131459e3ca93be1642cd185faac33d28989d280cba343bdfd7da1c23a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3d5c9591a4a321750a75891e65b3b53e086b2696f66c2b97f1282cd6f5277e0b"
    sha256 cellar: :any,                 x86_64_linux:      "f9ad1c5ed77cfcd6180603e6b4d4b3a058db5bd0087f5cf9fd1713c8adc3677f"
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
