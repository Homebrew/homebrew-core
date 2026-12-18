class Forcecli < Formula
  desc "Command-line interface to Force.com"
  homepage "https://force-cli.herokuapp.com/"
  url "https://github.com/ForceCLI/force/archive/refs/tags/v1.22.0.tar.gz"
  sha256 "6155b712f761c641320674f7f9740e4949e68f68322dbe1b95d6b0442f089e8d"
  license "MIT"
  head "https://github.com/ForceCLI/force.git", branch: "master"

  bottle do
    manifest_sha256 "e086117763786f0b4b024c3d7040bd37ddd2a318ac689898f44957d4a1045c18"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "493d32ce6d47cdd35d4d0025d2623f425e4ed1b15e8c0278d9e7d634bd22b56a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "493d32ce6d47cdd35d4d0025d2623f425e4ed1b15e8c0278d9e7d634bd22b56a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "493d32ce6d47cdd35d4d0025d2623f425e4ed1b15e8c0278d9e7d634bd22b56a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dec9786deab81c2fcfc7dfb2c0569ddf44ad9f0896fa95898134252eb26c2d05"
    sha256 cellar: :any,                 x86_64_linux:      "938f16d670e91906482242a6db74ba63a223c068544c5bb056144b606fca0800"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"force")

    generate_completions_from_executable(bin/"force", shell_parameter_format: :cobra)
  end

  test do
    assert_match "ERROR: Please login before running this command.",
                 shell_output("#{bin}/force active 2>&1", 1)
  end
end
