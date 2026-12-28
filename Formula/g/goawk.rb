class Goawk < Formula
  desc "POSIX-compliant AWK interpreter written in Go"
  homepage "https://benhoyt.com/writings/goawk/"
  url "https://github.com/benhoyt/goawk/archive/refs/tags/v1.34.0.tar.gz"
  sha256 "5ff86fc2ac04d56847ba57363eb6d6cc232776129a7659dce3c47617ebeb2504"
  license "MIT"
  head "https://github.com/benhoyt/goawk.git", branch: "master"

  bottle do
    manifest_sha256 "cd330a4a9c7fb7020694c0aa670b901b74fe77ec6a302759dff366e2b71b8338"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "353e50366610bbc31c19dc96b73a0668376929b8c65103802cfc7fc25abe0e9e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "353e50366610bbc31c19dc96b73a0668376929b8c65103802cfc7fc25abe0e9e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "353e50366610bbc31c19dc96b73a0668376929b8c65103802cfc7fc25abe0e9e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "02732cba84da93b5fa4e1f82de9e044fb6a457e717b63a2596f13bc1ba84234e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e1485f6b77d4d941177e0116db72808d9d6ecb4439e93c9f79c25d9802bce377"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", *std_go_args
  end

  test do
    output = pipe_output("#{bin}/goawk '{ gsub(/Macro/, \"Home\"); print }' -", "Macrobrew")
    assert_equal "Homebrew", output.strip
  end
end
