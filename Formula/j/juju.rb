class Juju < Formula
  desc "DevOps management tool"
  homepage "https://canonical.com/juju"
  url "https://github.com/juju/juju/archive/refs/tags/v4.1.0.tar.gz"
  sha256 "a398dfafe6a67cbf10b7de0ffe35d7db1e3e5851dffefbcf49aca2642ce6918e"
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
    manifest_sha256 "8435708cdaf3f0a080dc12879232b9433d4b12c858c5e4f994b0183b1357a92f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2b219e3f97b482895bd65545285b38447221039c3edcf7254d78a6f4e0ac34a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "666528a03234dcd858f007d5483563e1779d601a9077939a1505b667631f5642"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c5a1b1955b3bfa9a11bd12ed9fb857627b7b6436f304d6e50c4a16c04c2162bf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "19bc1ed89e4301435b8e88b768d477414bcd593eb86542d822b32e10edd25757"
    sha256 cellar: :any,                 x86_64_linux:      "36f72aa0edd449ce26a5396c2e6a00d20152bdbe303075d70488b0dcb24e51b6"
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
