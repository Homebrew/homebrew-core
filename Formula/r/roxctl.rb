class Roxctl < Formula
  desc "CLI for Stackrox"
  homepage "https://www.stackrox.io/"
  url "https://github.com/stackrox/stackrox/archive/refs/tags/5.0.1.tar.gz"
  sha256 "df332a7fd39adde13412f6e9f97cb12c20db6780ef68097b22abe7c7a6da144c"
  license "Apache-2.0"
  head "https://github.com/stackrox/stackrox.git", branch: "master"

  # Upstream maintains multiple major/minor versions and the "latest" release
  # may be for a lower version, so we have to check multiple releases to
  # identify the highest version.
  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "daac036f769e44aaf994edadadbf06a98bd1cf82ca505578239b946eeed617ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2933b3097b11e55afa6c7dcc59d0ddbce71a891603b669e2ade0f215cbe99959"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03f683e433253cb292a4b233fd22348a26b78d278989bef80306ada982a62b44"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b8c9ed9ede3459f61187bc3b7aa9729c4c729ee90fa326c13469075e478e7b3f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9f9eb0b8688ea4adb769effd4d198b08b14f3386de1772378f4e912c61d3da2b"
    sha256 cellar: :any,                 x86_64_linux:      "cbfeacca991093b7a054fe470a89d5164244b9a291672581681ee87cc0e3a010"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./roxctl"

    generate_completions_from_executable(bin/"roxctl", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/roxctl central whoami 2<&1", 1)

    assert_match "please run \"roxctl central login\" to obtain credentials", output
  end
end
