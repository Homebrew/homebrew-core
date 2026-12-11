class Juju < Formula
  desc "DevOps management tool"
  homepage "https://canonical.com/juju"
  url "https://github.com/juju/juju/archive/refs/tags/v4.0.17.tar.gz"
  sha256 "5c8a25ca966ae5d50b9d67f66bd35ebd761b6cb233305e97bded1e9865677ada"
  license "AGPL-3.0-only"
  version_scheme 1
  head "https://github.com/juju/juju.git", branch: "main"

  # Upstream releases can use a stable version format (e.g. 1.2.3) but be in an
  # unstable channel like 1/candidate, 1.2/edge, etc., so we only match versions
  # in a stable channel.
  livecheck do
    url "https://api.snapcraft.io/v2/snaps/info/juju?fields=version",
        header: "Snap-Device-Series: 16"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :json do |json, regex|
      json["channel-map"]&.filter_map do |release|
        next if release.dig("channel", "risk") != "stable"

        release["version"]&.[](regex, 1)
      end
    end
  end

  bottle do
    manifest_sha256 "fceb790df0dd9c4337f6b3217c170e6ab9dd74e759b72d9f02647a0179766ef0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9bca0aee25a51eaaf42834148e634e61912b7271c3c93d2d45eb8b876a288d8d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f21cddbb231a9cdf0917ea4537415a0fe12591fb3b64870865ca33bcdc2f100"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9c88972267cc8adf9b124dc34fa90436b3e9dbb2240cb04fbadb4f4462cf6ef6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c133f4d2a9a0c15fd220fb607dddc300deaab48a1e57317cd9b089d5a8b1d559"
    sha256 cellar: :any,                 x86_64_linux:      "1af021fbad8b726501555cfa7c5e9c7565b89caa960dd57c75f82305de88e458"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/juju"
    system "go", "build", *std_go_args(output: bin/"juju-metadata"), "./cmd/plugins/juju-metadata"
    bash_completion.install "etc/bash_completion.d/juju"
  end

  test do
    system bin/"juju", "version"
    assert_match "No controllers registered", shell_output("#{bin}/juju list-users 2>&1", 1)
    assert_match "No controllers registered", shell_output("#{bin}/juju-metadata list-images 2>&1", 2)
  end
end
