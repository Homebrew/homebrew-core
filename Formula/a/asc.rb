class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.13.0.tar.gz"
  sha256 "a64cce047c937ae1e644439344945455a90b103362b00d5cbd6435dd99e5abe9"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "b0a1f2c4cc634202573c7535b6abcd6990dd06339a95b42787c2c96e83463034"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5c237aa0c839d050edfffc4b5e66272f8c860c56a79b16f9e8119c04bc1921cf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "424037791ad876f2140c67511d1a2bbc3cd5bed07b546ba03e17df7fcbe0ed53"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c9bea1b2350433e46dabc9b5433ff22e765642889b1786ca163af909d4b853d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bb540a1a65bf4f264fdd947d3e1314e2feb6767cf820eeb5991c6ad3f7e9f33c"
    sha256 cellar: :any,                 x86_64_linux:      "0247045d3a5d9f2cdc04202272bba0d38251e408b57248df4a5c82b823817fa3"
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
