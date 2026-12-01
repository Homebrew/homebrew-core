class Lmod < Formula
  desc "Lua-based environment modules system to modify PATH variable"
  homepage "https://lmod.readthedocs.io"
  url "https://github.com/TACC/Lmod/archive/refs/tags/9.5.1.tar.gz"
  sha256 "cbbadec6ac27c2de37550297c7532027f22f6ebcf4692766b8a26239ecaa5a72"
  license "MIT"

  bottle do
    manifest_sha256 "bfa7d99f6f311253787b9ededdf58a83a072488056aad497c0e12a52099312c5"
    sha256 cellar: :any, arm64_golden_gate: "ab82ea8d0c59c7aac26d97459ce1036dd45f1d7c1b77f7cb856c4b7d98a5e112"
    sha256 cellar: :any, arm64_tahoe:       "749c581a884b1d7ad9eda9e015d08d02910a44f54910d4643ddecad514ff253e"
    sha256 cellar: :any, arm64_sequoia:     "2faddefd87907bde08d05975d65cca2ee198e6cc23f4dc478fe06bdd015b0978"
    sha256 cellar: :any, arm64_linux:       "6f2d284694ade7e63f2d581b0785e285ec814db714eeec43ea89577c550e9d32"
    sha256 cellar: :any, x86_64_linux:      "f7b2d4a4e81fa68c5716ffb7693fc5ca863c62893737605f74ccf1686a62f69b"
  end

  depends_on "luarocks" => :build
  depends_on "pkgconf" => :build
  depends_on "lua"
  depends_on "tcl-tk"

  uses_from_macos "bc-gh" => :build
  uses_from_macos "libxcrypt"

  on_macos do
    depends_on "gnu-sed" => :build
  end

  resource "lua-term" do
    url "https://github.com/hoelzro/lua-term/archive/refs/tags/0.8.tar.gz"
    sha256 "0cb270be22dfc262beec2f4ffc66b878ccaf236f537d693fa36c8f578fc51aa6"
  end

  resource "luafilesystem" do
    url "https://github.com/lunarmodules/luafilesystem/archive/refs/tags/v1_9_0.tar.gz"
    sha256 "1142c1876e999b3e28d1c236bf21ffd9b023018e336ac25120fb5373aade1450"
  end

  resource "luaposix" do
    url "https://github.com/luaposix/luaposix/archive/refs/tags/v39.tar.gz"
    sha256 "4b7adce5bae6f02523bc6efb6e0c778a2f42cd555f48391f8c8c070f6f408709"
  end

  def install
    lua = dep("lua").to_formula
    luaversion = lua.version.major_minor
    luapath = libexec/"vendor"
    ENV["LUA_PATH"] = "?.lua;" \
                      "#{luapath}/share/lua/#{luaversion}/?.lua;" \
                      "#{luapath}/share/lua/#{luaversion}/?/init.lua;;"
    ENV["LUA_CPATH"] = "#{luapath}/lib/lua/#{luaversion}/?.so;;"

    resources.each do |r|
      r.stage do
        system "luarocks", "make", "--tree=#{luapath}", "--lua-dir=#{lua.opt_prefix}"
      end
    end

    # configure overrides PKG_CONFIG_PATH with TCL_PKG_CONFIG_DIR value
    ENV["TCL_PKG_CONFIG_DIR"] = ENV["PKG_CONFIG_PATH"]

    system "./configure", "--with-siteControlPrefix=yes", "--prefix=#{prefix}"
    ENV.deparallelize # Work around "install: mkdir .../share/man: File exists"
    system "make", "install"

    # Remove man page which conflicts with `modules` formula
    rm man1/"module.1"
  end

  def caveats
    <<~EOS
      To use Lmod, you should add the init script to the shell you are using.

      For example, the bash setup script is here: #{opt_prefix}/init/profile
      and you can source it in your bash setup or link to it.

      If you use fish, use #{opt_prefix}/init/fish, such as:
        ln -s #{opt_prefix}/init/fish ~/.config/fish/conf.d/00_lmod.fish
    EOS
  end

  test do
    sh_init = prefix/"init/sh"

    (testpath/"lmodtest.sh").write <<~SH
      #!/bin/sh
      . #{sh_init}
      module list
    SH

    assert_match "No modules loaded", shell_output("sh #{testpath}/lmodtest.sh 2>&1")

    system sh_init
    output = shell_output("#{prefix}/libexec/spider #{prefix}/modulefiles/Core/")
    assert_match "lmod", output
    assert_match "settarg", output
  end
end
