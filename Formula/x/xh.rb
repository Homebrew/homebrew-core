class Xh < Formula
  desc "Friendly and fast tool for sending HTTP requests"
  homepage "https://github.com/ducaale/xh"
  url "https://github.com/ducaale/xh/archive/refs/tags/v0.26.4.tar.gz"
  sha256 "b4c19f8d4928161da8a04bd9036e1531b2f1193759058370c481192598bdf4be"
  license "MIT"
  head "https://github.com/ducaale/xh.git", branch: "master"

  bottle do
    manifest_sha256 "2b67960f5d0273d9914f34ea94781c816f56efb876f5499d015485e876448c3e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ac0c1b41c968bf176773b062eaa398fc1ea82a1b40a0777e11184a3e928f8735"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e3643b0c1d477d840ea6b9ab897cb7d77b1382d4ba95ba88e8a1fd9696b8597b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fa1b4aab070fcde4b5dfbc383c0f3e517b55263b72ec3e90260e961287975ade"
    sha256 cellar: :any,                 arm64_linux:       "1ea49a82222ba46fb97475bd5d25065508e34dbb077056a425ddbdc57fed696a"
    sha256 cellar: :any,                 x86_64_linux:      "106eef3cc7517d021f1ae3ee3b52dc7e174415321445eb025276d7937543d5f5"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    bin.install_symlink bin/"xh" => "xhs"

    man1.install "doc/xh.1"
    bash_completion.install "completions/xh.bash" => "xh"
    fish_completion.install "completions/xh.fish"
    zsh_completion.install "completions/_xh"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/xh --version")
    assert_match "Accept-Encoding: gzip, deflate, br, zstd", shell_output("#{bin}/xh --offline https://httpbin.org/get")
  end
end
