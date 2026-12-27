class Rojo < Formula
  desc "Professional grade Roblox development tools"
  homepage "https://rojo.space/"
  # pull from git tag to get submodules
  url "https://github.com/rojo-rbx/rojo.git",
      tag:      "v7.8.1",
      revision: "f486090545b4d6168d1ee7b91d474e5a6e9616fd"
  license "MPL-2.0"
  head "https://github.com/rojo-rbx/rojo.git", branch: "master"

  bottle do
    manifest_sha256 "9a59f10cba180d3e83f9777fe04d7fb6d1c4ee131d68bbec79fdb46709fe1283"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "61ba15af0e8b0de99e4f422bbbedc198e07cc80d73cced727f28c4c922586068"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "12056fa1d5649268c607bd2073e3486d281d8c3954c53f8493ced5bf6e481954"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9feae41868c08f2563d09a372cc71cce8c8c132ae9d694f7ef015294b46b40ce"
    sha256 cellar: :any,                 arm64_linux:       "b192ccac4cd1014bb18fd7338a2377083676ea2ca44b1aeebe772778403b083c"
    sha256 cellar: :any,                 x86_64_linux:      "e659f92d186f114eaca69e44c0b70b0cbb40f25c91348d60ae6bf1f8ddefe1d3"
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
