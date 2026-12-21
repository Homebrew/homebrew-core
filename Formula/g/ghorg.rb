class Ghorg < Formula
  desc "Quickly clone an entire org's or user's repositories into one directory"
  homepage "https://github.com/gabrie30/ghorg"
  url "https://github.com/gabrie30/ghorg/archive/refs/tags/v1.11.19.tar.gz"
  sha256 "80b561caf21e29f780756fa8c79800740c9fe0a2f4e8345cc0538ca2a8dfc725"
  license "Apache-2.0"
  head "https://github.com/gabrie30/ghorg.git", branch: "master"

  bottle do
    manifest_sha256 "3ea69c38e4a8701dcc41541bc682d295c5da77e9dd338a120debd7dc5ef9ec8e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c09c4878ed9efa5aa6a76c3548cf7a9f5d3ac79735d31981f25089dcb0650eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c09c4878ed9efa5aa6a76c3548cf7a9f5d3ac79735d31981f25089dcb0650eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c09c4878ed9efa5aa6a76c3548cf7a9f5d3ac79735d31981f25089dcb0650eb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "002c16da69fa97c66e96e6aa6b499c7e8863106b51902ab427a2670e34d8c01d"
    sha256 cellar: :any,                 x86_64_linux:      "6025a491f68aa2fff1273a2ed300a9351566d6db4a439f0479a9f6f96e3cb7fe"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"ghorg", shell_parameter_format: :cobra)
  end

  test do
    assert_match "No clones found", shell_output("#{bin}/ghorg ls")
  end
end
