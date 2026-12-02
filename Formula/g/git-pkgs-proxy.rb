class GitPkgsProxy < Formula
  desc "Lightweight caching proxy for package registries"
  homepage "https://github.com/git-pkgs/proxy"
  url "https://github.com/git-pkgs/proxy/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "fb8e1a20f251e307eb02e1bf6010d5ec525aacb27abfabc557d53eb90a6711ec"
  license "GPL-3.0-or-later"
  head "https://github.com/git-pkgs/proxy.git", branch: "main"

  bottle do
    manifest_sha256 "d5d838a6b0a0dc133e163b7ccb7224a45f006ac92d8e508e109b624cdad86dd0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4f76e5b8064d7a46b8fc6606a77d59684c082dece1c52245533b3bdd54158b04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d1714cd61b21feb43ad5681dcf76ed9a3d9a460deaccd712fca26d05ac71cce1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "63e7bad5218b3c5afae7bfcd2219ad7ee00278ce711f65409e9c67fd7542db7b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ba43398590c0c70dc376c08956ce018d7d09252992d0bd5e448296fc57836f79"
    sha256 cellar: :any,                 x86_64_linux:      "12860d16c22c0e49e3cb724f3ebab1651ccc6c4062ff6d2002c90dee43396a72"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.Version=#{version}
      -X main.Commit=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"proxy"), "./cmd/proxy"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/proxy -version")

    output = shell_output("#{bin}/proxy stats 2>&1", 1)
    assert_match "database not found: ./cache/proxy.db", output
  end
end
