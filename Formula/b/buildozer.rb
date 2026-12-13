class Buildozer < Formula
  desc "Rewrite bazel BUILD files using standard commands"
  homepage "https://github.com/bazelbuild/buildtools"
  url "https://github.com/bazelbuild/buildtools/archive/refs/tags/v10.3.0.tar.gz"
  sha256 "702c430e765721c7936e60904bbd61d66a1830940caefc03b8f0df08281a50f1"
  license "Apache-2.0"
  head "https://github.com/bazelbuild/buildtools.git", branch: "main"

  bottle do
    manifest_sha256 "964336e4c42920c707efba9af1c47c28e6b0542f4068a2ce40a7b9a935c596b0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "432eb1c63f7f0398e942d864db94684291ed32765e6ef26ba2419487d38bb69e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "432eb1c63f7f0398e942d864db94684291ed32765e6ef26ba2419487d38bb69e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "432eb1c63f7f0398e942d864db94684291ed32765e6ef26ba2419487d38bb69e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aab6c96cf38960fa8e40405bc5428839d9eb68d3eaaa09bb87966d0bcf8f44fd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "619f944f2e1950fb82a1ce0e736cd934f4fadcf9b3b542e7b4bdc54c8fbf5655"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./buildozer"
  end

  test do
    build_file = testpath/"BUILD"

    touch build_file
    system bin/"buildozer", "new java_library brewed", "//:__pkg__"

    assert_equal "java_library(name = \"brewed\")\n", build_file.read
  end
end
