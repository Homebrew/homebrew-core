class Bottom < Formula
  desc "Yet another cross-platform graphical process/system monitor"
  homepage "https://clementtsang.github.io/bottom/"
  url "https://github.com/ClementTsang/bottom/archive/refs/tags/0.16.1.tar.gz"
  sha256 "01dc61db74b9ad9d202ec8d095c6a8cb8fcdc56bdd3eef79e271d67de9a9c72f"
  license "MIT"
  head "https://github.com/ClementTsang/bottom.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1d07df239c2ca328788795c5409a037402076185c349147c0ef4229398d08ed0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "46b5b4dce8869aa2b1f860d605f3e7c0643454aa5f1eef4163d69b558019cdc3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3139f5e4bba40101bd3eca4e66d9cdc257726c6c8dec875c9b740c258d750a88"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8472febd445965296f5af57bf072be6e7b1a69b02d626a5deb00c954414592f3"
    sha256 cellar: :any,                 arm64_linux:       "2eb8dc3c7983fbf31762402719445767b33481a9ac4e30f39419dbfb0db3007b"
    sha256 cellar: :any,                 x86_64_linux:      "d4a77c3aa3d209ca1de6ff66b64dc0c4fb2e7248054278f5773ef7b050494bfa"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # enable build-time generation of completion scripts and manpage
    ENV["BTM_GENERATE"] = "true"

    system "cargo", "install", *std_cargo_args

    # Completion scripts are generated in the crate's build
    # directory, which includes a fingerprint hash. Try to locate it first
    out_dir = "target/tmp/bottom"
    bash_completion.install "#{out_dir}/completion/btm.bash" => "btm"
    fish_completion.install "#{out_dir}/completion/btm.fish"
    zsh_completion.install "#{out_dir}/completion/_btm"
    pwsh_completion.install "#{out_dir}/completion/_btm.ps1"
    man1.install "#{out_dir}/manpage/btm.1"
  end

  test do
    assert_equal "bottom #{version}", shell_output("#{bin}/btm --version").chomp
    assert_match "error: unexpected argument '--invalid' found", shell_output("#{bin}/btm --invalid 2>&1", 2)
  end
end
