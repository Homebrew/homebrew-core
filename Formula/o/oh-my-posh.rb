class OhMyPosh < Formula
  desc "Prompt theme engine for any shell"
  homepage "https://ohmyposh.dev"
  url "https://github.com/JanDeDobbeleer/oh-my-posh/archive/refs/tags/v33.7.0.tar.gz"
  sha256 "138094eb756bbe33ab3440c3af360fb18140beb955fd95983cd9a8a5a33e4a23"
  license "MIT"
  head "https://github.com/JanDeDobbeleer/oh-my-posh.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "331e209237071a2900d7856ec0528763c07c58fce68222c76601189b11625bb6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7dbe7a6a9fb1cb4439039cf18f7b70402611836a99ece28ad96d3091f86a10c9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b99f3026aab680307df97f5967e76ad92fd1ece30238339454d4fc913f4f7e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "24e82a2e1416ec1058599f592857c9de60fa357c1f14a0e7a2b89afd97c34a35"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5a8699d245934d4bda20c00dbf841d1da60d43f4655f33b83b196fca9590628d"
    sha256 cellar: :any,                 x86_64_linux:      "5ec3d5aaa6e73840fefbb0b099cab5c97e831ecd0799004cd3a1cc7ae92f2bca"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "src"
  end

  def install
    ldflags = %W[
      -X github.com/jandedobbeleer/oh-my-posh/src/build.Version=#{version}
      -X github.com/jandedobbeleer/oh-my-posh/src/build.Date=#{time.iso8601}
    ]

    cd "src" do
      system "go", "build", *std_go_args(ldflags:)
    end

    prefix.install "themes"
    pkgshare.install_symlink prefix/"themes"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oh-my-posh version")
    output = shell_output("#{bin}/oh-my-posh init bash")
    assert_match(%r{.cache/oh-my-posh/init\.\d+\.sh}, output)
  end
end
