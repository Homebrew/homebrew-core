class Ghorg < Formula
  desc "Quickly clone an entire org's or user's repositories into one directory"
  homepage "https://github.com/gabrie30/ghorg"
  url "https://github.com/gabrie30/ghorg/archive/refs/tags/v1.11.22.tar.gz"
  sha256 "736284074d895d1e59b1f01921549ab34c7a77f7ada6a56397e4d00099fe93c5"
  license "Apache-2.0"
  head "https://github.com/gabrie30/ghorg.git", branch: "master"

  bottle do
    manifest_sha256 "0cec6fae1c754aa2203ce022acb83579bafbc6cf807b158f2279f2dfb776e85e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "525ce8b91f5402b7791784090d7bc2428283d64e341c8face6fa975cad2e1138"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "525ce8b91f5402b7791784090d7bc2428283d64e341c8face6fa975cad2e1138"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "525ce8b91f5402b7791784090d7bc2428283d64e341c8face6fa975cad2e1138"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d3269463e38887d6456e4f6fadfe84e94986fab39b564da019c783d9bb420e43"
    sha256 cellar: :any,                 x86_64_linux:      "0b004cc69b038c0de9a66aa4d7fe16edcf9a0afbd4278a3bd6ad9b23f5ddc65a"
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
