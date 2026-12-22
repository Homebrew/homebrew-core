class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.21.5.tar.gz"
  sha256 "e8fcc721050f6d9393387e54cf456a57b94c8ab0d56e3247aab6981f31d1bee4"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "35de5e920c0415964c55a8f94df5d6872fa440306cebb83203b1978a1a979292"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9e5ab8cb38e662308d52c3c348fe531008183881ae6fce69d21d1acad7a3aeca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7b179667c98e4aa8181c1c5319ad1fbacd1e9da358d049a321a5f0cefc5b3dee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d586414279097d51be10f5cb1f17cb115fac0758df9c2889817ef3c677df1f02"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "993297e6f8e7bab8a8ab81bcc967b89945d2b4cdeeb43613530eeb2153c2b808"
    sha256 cellar: :any,                 x86_64_linux:      "5c6027aac593ea0a5c7448ea2bc36ec1047462534925744ee08c98268a28f1b6"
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
