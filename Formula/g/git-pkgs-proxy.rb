class GitPkgsProxy < Formula
  desc "Lightweight caching proxy for package registries"
  homepage "https://github.com/git-pkgs/proxy"
  url "https://github.com/git-pkgs/proxy/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "2eb45257964be24b3670897c1beea4005e38d6434590e55f8312c9a0c2cfaea3"
  license "GPL-3.0-or-later"
  head "https://github.com/git-pkgs/proxy.git", branch: "main"

  bottle do
    manifest_sha256 "2b8e02fe064254531fbd6018774f91faee9b62d336ee2d9eb395f5f9eee14c36"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "03d9ff2620ca11a70ef81bf134c96c09a3f2a921283dc88c21f0007ea257a72d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05f47df368a3a489157e862eadfd05ad2fe85f9d54760857c08fceb141f35e52"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b73c13f87c290224c461213b567cf6caf77026420ea34878a2e96fb2583760fd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8049dbc5d3d1ba03640bb0ae7c2a326517f4f11de53ec404395034e30cecac6b"
    sha256 cellar: :any,                 x86_64_linux:      "83113bd5378a0b8b27065863c6d8f6e1dc61eb8ea0aff534679f64d759a1503f"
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
