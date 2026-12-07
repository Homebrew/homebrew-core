class Busted < Formula
  desc "Elegant Lua unit testing"
  homepage "https://lunarmodules.github.io/busted/"
  url "https://github.com/lunarmodules/busted/archive/refs/tags/v2.3.0.tar.gz"
  sha256 "1669a4f59ff9e08ad4b38d4212ad8cdd4519209101e3af5459a596d5ad9a7d24"
  license "MIT"
  revision 1
  head "https://github.com/lunarmodules/busted.git", branch: "master"

  bottle do
    manifest_sha256 "2ea26cb3af441cff61ca6f66ccdc6e160ba3b535c5632373d07bb14d48b402b7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "82567727e44a170453f9d3d6a43c29465ae31658631f181bdcd2a93f78278c49"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b365b5128600da6de31d3d468d99d5008fb2c1a359362de3fbf7b206e9b307c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cbb42897d81c69d3e00608baa5e8794c24cd5a8e7c88630d94f2c123b358b962"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "85ced43b2770a173da2f8ab203fc0014ce265728fcdad2068fdea82c29b0ef78"
    sha256 cellar: :any_skip_relocation, sonoma:            "71b2b448322e152cb75656508cad75d28fbec3a66dcf804d87d9c8621853428c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b7031313aeb06f0e4cbc1610759e962b0494670f28707c7843248f74ece309e4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e6f66483354265a0fb9b8648ca9038154805516078072e888c56c78eb533bb3b"
  end

  depends_on "luarocks" => :build
  depends_on "lua"

  uses_from_macos "unzip" => :build

  resource "lua_cliargs" do
    url "https://luarocks.org/lua_cliargs-3.0.2-1.src.rock"
    sha256 "a2dfbd3f0236eaf4b0421dbd06a631d92b550335eb263b7283e1161a6e90d92e"
  end

  resource "luasystem" do
    url "https://luarocks.org/luasystem-0.7.1-1.src.rock"
    sha256 "8c117ec62b223333d8494c5dd2158bffb972ac7cf501ac8d0eb0e856211383ed"
  end

  resource "dkjson" do
    url "https://luarocks.org/dkjson-2.11-1.src.rock"
    sha256 "ddf3444076d3cf9a63dd797e56cbcf764e0d121de8456bc23a7d7acb4dcb1506"
  end

  resource "say" do
    url "https://luarocks.org/say-1.4.1-3.src.rock"
    sha256 "90a1c0253ec38d6628007eef0b424d0707d0f3e0442fce478a627111eb02bb07"
  end

  resource "luassert" do
    url "https://luarocks.org/luassert-1.9.0-1.src.rock"
    sha256 "146a7b2ec8e0cadf7dbca6dc993debcd2090e0e4fdf5c632d9f4ec20670357dd"
  end

  resource "lua-term" do
    url "https://github.com/hoelzro/lua-term/archive/refs/tags/0.08.tar.gz"
    sha256 "8ff94f390ea9d98c734699373ca3b0ce500d651b2ab1cb8d7d2336fc5b79cded"
  end

  resource "luafilesystem" do
    url "https://luarocks.org/luafilesystem-1.9.0-1.src.rock"
    sha256 "3de68d619f6ad95a27f4728814375447d921305194b7050dee6199057c31282f"
  end

  resource "penlight" do
    url "https://luarocks.org/penlight-1.15.0-1.src.rock"
    sha256 "ba138b8bbc916f42adb5b876c48d254114f416e8867902f8c34fea2788140973"
  end

  resource "mediator_lua" do
    url "https://github.com/Olivine-Labs/mediator_lua/archive/refs/tags/v1.1.2-0.tar.gz"
    sha256 "faf5859fd2081be4e9e4fb8873a2dc65f7eff3fd93d6dd14da65f8e123fcff9b"
  end

  deny_network_access!

  def install
    args = %W[
      --tree=#{libexec}
      --lua-dir=#{formula_opt_prefix("lua")}
    ]

    resources.each do |r|
      r.stage do
        if r.url.end_with?(".rock")
          system "luarocks", "build", *args, Dir["*.rock"].first
        else
          system "luarocks", "make", *args
        end
      end
    end

    system "luarocks", "make", *args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    test_file = testpath/"test.lua"

    test_file.write <<~LUA
      describe("brewtest", function()
        it("should pass", function()
          assert.is_true(true)
        end)
      end)
    LUA

    assert_match "1 success / 0 failures", shell_output("#{bin}/busted #{test_file}")

    assert_match version.to_s, shell_output("#{bin}/busted --version")
  end
end
