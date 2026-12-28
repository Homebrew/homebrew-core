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
    manifest_sha256 "201b9143de745edade6daabc2f483012722fbbd3cbca91e7a9a5b21f8da45764"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c017e393aafa0a5351f9d632d1c219f8a7491f4c75832b38b9e6aee8443fb63"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2ee32d477e65d6cd14d1a0623a56b1c0a780f8aeccc6884e03a6d77c4cbe7f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e191ccc7ae616f22ef97c19d378cfc6972accb69fb4f845bf6a04ad6241f63ee"
    sha256 cellar: :any,                 arm64_linux:       "2c3c1bc4aae6d3afd59ac99884de0210ae34fbbb5305a685e92c3f28274955d1"
    sha256 cellar: :any,                 x86_64_linux:      "b9fed100ffdf56f318fa9cd30748f24937159bf8bd029630f84fbd9a20d29bd0"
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
