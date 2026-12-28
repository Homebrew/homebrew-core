class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.23.0.tar.gz"
  sha256 "35f319f5981ff160eda5aecdb88ef5429f70e5feed8a77dbe7a38ed17b5ae12a"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "f93e018e1156ae9ae74a458e930fdab70b3404708eb25cf92421c91bfa9b5c73"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fcb549691cc6b00ef1c8eca98fa57077c945943a0564573cd8dd06450934bffa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ce0251116342e77784b2d42f50838a8c3d146a5c4c50a7f2c8366f95c30d121"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e464e0ed73417a5d4f910d7b729a434a2d5ebe0bf6a9ae4d037d3fd516faa684"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "139d1ea4fd6949c21f87f03ae700c9b31502ae557ccf7aee9350b574bfbb8dc9"
    sha256 cellar: :any,                 x86_64_linux:      "00c252d0c6097fa3c228f1828ba52b9605f9b2b8260461e74b3baeb087b88157"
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
