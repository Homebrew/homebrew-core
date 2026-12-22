class OhMyPosh < Formula
  desc "Prompt theme engine for any shell"
  homepage "https://ohmyposh.dev"
  url "https://github.com/JanDeDobbeleer/oh-my-posh/archive/refs/tags/v33.4.3.tar.gz"
  sha256 "7622e59ca5b65b2be737ad299f5ae80c8280abde3256d0a38d5e455c8a9b7696"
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
    manifest_sha256 "eece5789f8c04cb1468771704a495975728f0f411e1d1e25fc2eb3d3242a2901"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1897b53ee1b228839eeb890b3e32591fc0ddefde12dd60d265bdf97b0f6bdf57"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3779b5a13bcc922ebdc810994212a41335c67f1dc63c3e1136879dc79c4127a8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5fe240663a227ebd0355d9837176a48d9ff5eb84056dfd8478c2ae0c2c8d1402"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "15071f564a358f6ed6daa35b7e4b135782304a6b44809428cf278fa6c2e15ae6"
    sha256 cellar: :any,                 x86_64_linux:      "f64a38b468cfc3bb95ce06b05057cc6dbf4c5e11b78f0d12c26cbf1cef938f41"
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
