class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.19.2.tar.gz"
  sha256 "f761a5fcea8e806dc97d5eebb3af116dfc81e83a291c608a14176ec2d2308b3f"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "9d03154a66c3adb565c03002ebdf0af09f58bd15cf80204814fdd285ff753f8b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c30bbdfbb756b236aa04ea85f9e4495fd3392f0bff64820b9e70786a2b855438"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1728f49a65eb844a0b7d8bd82219751b9771f92b52a6db3083c7efadf63fa0a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2da4135d26d3152276047b7755158ced9ff6bf1b10cea1f070e566367e5fc3d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3d8e9cd629705cba90920076b2a52f3ac22c0883cb4367f401c28d6155640cea"
    sha256 cellar: :any,                 x86_64_linux:      "f718935151788f61f40fd1c6df12a7d0db012ea3f768395a0353da4f85f2a02d"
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
