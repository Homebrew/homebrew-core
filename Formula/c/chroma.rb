class Chroma < Formula
  desc "General purpose syntax highlighter in pure Go"
  homepage "https://github.com/alecthomas/chroma"
  url "https://github.com/alecthomas/chroma/archive/refs/tags/v3.1.1.tar.gz"
  sha256 "fd2cf23c32adefd01f6c2308094d83f79130e47a6bfc5a5ab58246556a70877e"
  license "MIT"
  head "https://github.com/alecthomas/chroma.git", branch: "master"

  bottle do
    manifest_sha256 "a76d35878e97f21763c6bd304437e134bf80e74ba96980acf99de545de092889"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3d22245b06f7c0945b32f5b20f41b229bac15629bab28803e3e7b3ee8cafd0b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d22245b06f7c0945b32f5b20f41b229bac15629bab28803e3e7b3ee8cafd0b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3d22245b06f7c0945b32f5b20f41b229bac15629bab28803e3e7b3ee8cafd0b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e11879e199032ab99f77d7e6ee2cb4c524bd7d62066a3e50abd002990e3589c5"
    sha256 cellar: :any,                 x86_64_linux:      "f42dbfa5980fe663f04974836d42711f5f98e74a86eb044732e1aeac52a96141"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "cmd/chroma"
  end

  def install
    cd "cmd/chroma" do
      system "go", "build", *std_go_args
    end
  end

  test do
    json_output = JSON.parse(shell_output("#{bin}/chroma --json #{test_fixtures("test.diff")}"))
    assert_equal "GenericHeading", json_output[0]["type"]
  end
end
