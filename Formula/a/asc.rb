class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.10.0.tar.gz"
  sha256 "0169f2bb79ac02e0d1aae07d7680180c30bc0b5de3685d2a1adc410d9c2288d9"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "04a721ca6592eab338cf3d08cc5aa4e2811e2a01e6a80c1d04f2756071bd5892"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab49f27ba6e39cc5cf7fb54b0d481935d85c9225e14b830a44556dedef49251f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2932686d604fcf4dd84b8552f6bc97b3496d947531014899d671089ad53feeae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "410a8f34e89c9572e525b643e9d3be2c1fc62ea9c3de240a5e3725a9de1490a7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0ad30c86fcd3b19ced946130260cafa09b902b3ed127cf26d0684bf0a44572e2"
    sha256 cellar: :any,                 x86_64_linux:      "75fde06ace1218fb2eaa4efac767a6a1626dd7c0e4284c0a71a9b6a0760e57e7"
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
