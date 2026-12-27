class Stylua < Formula
  desc "Opinionated Lua code formatter"
  homepage "https://github.com/JohnnyMorganz/StyLua"
  url "https://github.com/JohnnyMorganz/StyLua/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "27018cb66367994629a1c223af3ecaec43ca284e0c82bf27f8b8b4c92075e2f0"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "d307f22620e8a234ac1cfc13a2ab3f46d4f471089a7de5b59bf4ec2d081e5267"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "baeab389629e91e3a98e90fe32385d93252958348a623067d5ac7e56d19244c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "baeed4fa75f7c84b1312a6a207b5c64fbee6daa4b18467147a996766e3e2900c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d3655cf7c7bfd9635a67d35f8c5bcfbe888604bd2c99c048a305b3878f3cc563"
    sha256 cellar: :any,                 arm64_linux:       "af0e891ce49b609add7e04f1ad97c5ea93a93006023c0a4583e50ccec6bd9125"
    sha256 cellar: :any,                 x86_64_linux:      "34aad837966395fd57d7a90f5bcf11cdd4871b979eeaaa0177b4712535f90a58"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--all-features", *std_cargo_args
  end

  test do
    (testpath/"test.lua").write("local  foo  = {'bar'}")
    system bin/"stylua", "test.lua"
    assert_equal "local foo = { \"bar\" }\n", (testpath/"test.lua").read
  end
end
