class Roxctl < Formula
  desc "CLI for Stackrox"
  homepage "https://www.stackrox.io/"
  url "https://github.com/stackrox/stackrox/archive/refs/tags/5.0.2.tar.gz"
  sha256 "1a379d32ba1ce06b56dd62e5ac9997216f25793724fd761b448e00f2a177a259"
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
    manifest_sha256 "fa087fe88c19af059ab8fc749ccbdef3dd17d0695feba159229285f6bbcb11fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "274f86fc6ae6a4d11ec4afa6f4438f6b5847283f2e20d909808c33b8a9fe1f3b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfcb66e6697ea01bff20b21f4d05e6a78af2faeaed0e39da9e1ef0a407565763"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9835657a11436b7dc848d046007a5d7bf6db37832c17d24456f160129dc1771c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0c5411a7f2957083d168650a101d531edf2504c3c39870689437b1561f15565c"
    sha256 cellar: :any,                 x86_64_linux:      "52808a182c1f141a6d4e25fcecdc8d16571bea27880391e44ff8d60fa69a51dc"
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
