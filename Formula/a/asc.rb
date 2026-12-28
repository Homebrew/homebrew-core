class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.23.1.tar.gz"
  sha256 "9fa9b349bcac5e5bdbef9c68bfc2324be856087c5b46423dd62e5a50c3885b31"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "b5ba61b13b52a6c557fb50a6fb600d76ad1ec11ca628e87b631d3871686a5101"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b19e9859ae6cc952af0d1ce47a58147a5dd04dac6150d99c76480ff3a1f6f151"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a9157f2f57d00a1eeeeeac63f96995633d8d48e0a6b5879a019145b94952aaaf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f87c2ffea05feef7cbc2c736582cdaf2836c4a3478e72db045aace9fa9a9fbb1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1f91e7223976fe09b7485998e80c54c8a455a319cd54e33b200a63953faa842f"
    sha256 cellar: :any,                 x86_64_linux:      "470d514468af184ea2e3ff28484936333422c9a8d22493dca7ece681cb92cd86"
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
