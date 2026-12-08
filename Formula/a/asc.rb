class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.16.1.tar.gz"
  sha256 "7f9db81a2032a94d71bd37ce289f4ce607c535668633ced234d5b3b3c5f45cce"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "7723285244a186e6e7d201437294e07366ce8304a0b4e31c2c590fc3e7df1723"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a52a3970bef7bc956bce9bde7587552752e7f410406de460e6472b433a759686"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8a3b3dd84220a2596ebfbaddf28bdeab98d62968a3747ec17f18e4ac4fa203fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "94cd28550eda7fedd2377efc82a0d74c69f8456dddd07cdb588fcf26b0ddf4bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "44ed64ffd2ae435743bb92b697b3e8df9b0d167f8b98e3bfaac0c0ba10b78646"
    sha256 cellar: :any,                 x86_64_linux:      "8e570d22e36d1ecc40eab00638d608772f26cac52ac149f3673b7252ec661368"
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
