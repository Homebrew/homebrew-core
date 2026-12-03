class Chroma < Formula
  desc "General purpose syntax highlighter in pure Go"
  homepage "https://github.com/alecthomas/chroma"
  url "https://github.com/alecthomas/chroma/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "db9377124fb47de9b57335ad754012c8a589a9959dff0e1e7f4853433d4798c0"
  license "MIT"
  head "https://github.com/alecthomas/chroma.git", branch: "master"

  bottle do
    manifest_sha256 "4c83bf0959ea4a5b46779752e92cfa49da0456d792ee4300acd92c049cbf35c8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5acec6b1481b578fdd7a50fa801c914797c4a26a249c9d7157ccad9f8b5eff4e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5acec6b1481b578fdd7a50fa801c914797c4a26a249c9d7157ccad9f8b5eff4e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5acec6b1481b578fdd7a50fa801c914797c4a26a249c9d7157ccad9f8b5eff4e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5a8572f6caf43b9e9b3819ee4f9398d9fab68901711c91c62c833581a6f44d61"
    sha256 cellar: :any,                 x86_64_linux:      "e6a41bc394033b64f9c881bea20bca1c841813b1ee702415e492ef665e58c1f1"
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
