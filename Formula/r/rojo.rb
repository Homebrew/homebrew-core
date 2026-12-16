class Rojo < Formula
  desc "Professional grade Roblox development tools"
  homepage "https://rojo.space/"
  # pull from git tag to get submodules
  url "https://github.com/rojo-rbx/rojo.git",
      tag:      "v7.8.0",
      revision: "588c7b82bd2c05a8935a787cc6050e5bfa1b434a"
  license "MPL-2.0"
  head "https://github.com/rojo-rbx/rojo.git", branch: "master"

  bottle do
    manifest_sha256 "f2db4756b232704219815d39b35b1e4e4ca83631afd4d66676a121f5cb3c67ab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6228a79ecd48ebd7b76f6d7d5834e238f46c534711a5e1df17bd8f063a94bd4f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "541fde0047294d97726141bd2daa8448d677fc4490a9c7f5dd4b8633209afaa5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9e3adc51ee15abf6f3a94641c59d0973d97f363322da4cc183f1a2f8cc554e33"
    sha256 cellar: :any,                 arm64_linux:       "fa05350e29f005b271dc99cec03ace4ae7af0dfcae1bcab8427db37b7a860df0"
    sha256 cellar: :any,                 x86_64_linux:      "cb83dc84e5c30d36c1079fa8702c20f440cee5cf5e583d5aa44c65a137cda07a"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    system bin/"rojo", "init"
    assert_path_exists testpath/"default.project.json"

    assert_match version.to_s, shell_output("#{bin}/rojo --version")
  end
end
