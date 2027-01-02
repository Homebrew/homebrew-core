class Portop < Formula
  desc "Terminal UI showing which processes are using TCP and UDP ports"
  homepage "https://github.com/padovanl/portop"
  url "https://github.com/padovanl/portop/archive/refs/tags/v0.4.2.tar.gz"
  sha256 "a31e58d0bf0368f2aa27c144de8d19a4b94add6818bc95546c8a2e78f34ca02c"
  license "MIT"
  head "https://github.com/padovanl/portop.git", branch: "main"

  bottle do
    manifest_sha256 "53fda82909c7e63be1ff733a075bc36e43ba522d78f7d0f7ee1c06ad560d0e3c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bec314a43a34d6d01ad464c7e7ab99eac1b71537980b5fb52866735d9d8efae7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bec314a43a34d6d01ad464c7e7ab99eac1b71537980b5fb52866735d9d8efae7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bec314a43a34d6d01ad464c7e7ab99eac1b71537980b5fb52866735d9d8efae7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "248ea96d6a70819c97af3d33989d6dba824dbef611adb1d7548f44b32e153ec3"
    sha256 cellar: :any,                 x86_64_linux:      "4d4fb17dc5fd9ba06c77af4bd4eaec78e4158a8807edbde8f10db4f7c5a1a02f"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/padovanl/portop/internal/cli.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/portop"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/portop --version")
    assert_kind_of Array, JSON.parse(shell_output("#{bin}/portop --json"))
  end
end
