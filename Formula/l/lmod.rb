class Lmod < Formula
  desc "Lua-based environment modules system to modify PATH variable"
  homepage "https://lmod.readthedocs.io"
  url "https://github.com/TACC/Lmod/archive/refs/tags/9.5.2.tar.gz"
  sha256 "53c0186cdd28b6defe2523218d17168d953a3265b042d6dd036d55e8d85d32f3"
  license "MIT"

  bottle do
    manifest_sha256 "151093b45fdd04ee23889c4492ffa4c6cf75e5503138c83395d6954d650ab42b"
    sha256 cellar: :any, arm64_golden_gate: "760c168508da24248dad896cca0b3586bd583e36bc59bea4e73f4cee360c0788"
    sha256 cellar: :any, arm64_tahoe:       "1d8c049e388989e3a9673b086632240a6211d037eb7078471a3a6c479b6ecd63"
    sha256 cellar: :any, arm64_sequoia:     "976fc39d502644484708e18707e010cb0c7660d8f0f483212f75f701dc7ffde2"
    sha256 cellar: :any, arm64_linux:       "d9a2fcccdfdf66e37ea479fb6c9ba3f533e1f8d54f0e8fe5d314acea1d56df24"
    sha256 cellar: :any, x86_64_linux:      "2df44b57666bc1934440df64e7097cf713c5c6f5b31c415fabb302202bc47ddb"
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

  resource "luarocks-build-luke" do
    url "https://luarocks.org/manifests/gvvaughan/luarocks-build-luke-0.3.2-1.src.rock"
    sha256 "ef71604849fd59e2e5d2749ba7f3281b80facadd3fc12094603d561517691331"
  end

  resource "std.normalize" do
    url "https://luarocks.org/manifests/gvvaughan/std.normalize-5.1-1.src.rock"
    sha256 "da55fe69804ee7d1bbae0d37c345f4db9f8f315a758b3b52dd6b6d75ad427353"
  end

  resource "luaposix" do
    url "https://github.com/luaposix/luaposix/archive/refs/tags/v39.tar.gz"
    sha256 "4b7adce5bae6f02523bc6efb6e0c778a2f42cd555f48391f8c8c070f6f408709"
  end

  deny_network_access!

  def install
    lua = dep("lua").to_formula
    luaversion = lua.version.major_minor
    luapath = libexec/"vendor"
    ENV["LUA_PATH"] = "?.lua;" \
                      "#{luapath}/share/lua/#{luaversion}/?.lua;" \
                      "#{luapath}/share/lua/#{luaversion}/?/init.lua;;"
    ENV["LUA_CPATH"] = "#{luapath}/lib/lua/#{luaversion}/?.so;;"

    args = ["--tree=#{luapath}", "--lua-dir=#{lua.opt_prefix}"]
    resources.each do |r|
      r.stage do
        if r.url.end_with?(".rock")
          system "luarocks", "build", *args, Dir["*.rock"].first
        else
          system "luarocks", "make", *args
        end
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
