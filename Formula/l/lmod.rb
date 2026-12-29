class Lmod < Formula
  desc "Lua-based environment modules system to modify PATH variable"
  homepage "https://lmod.readthedocs.io"
  url "https://github.com/TACC/Lmod/archive/refs/tags/9.5.3.tar.gz"
  sha256 "ec0479e5e3d04934443b5e1b1b143825ed73f9c647e619e89ec279ffbd4db2de"
  license "MIT"

  bottle do
    manifest_sha256 "4dfacdaebc5d65930fc9ca220eb28115099b91beb4113dbd834e21d0d5c7b33f"
    sha256 cellar: :any, arm64_golden_gate: "a0cda5a4042c056466a108d31eb05b141e87aebad568b32eca10d0d3b8181900"
    sha256 cellar: :any, arm64_tahoe:       "6264c4a218091c1684c3aa6ab3872c2fc3c8071b5f9576fa5721d184aeddd70b"
    sha256 cellar: :any, arm64_sequoia:     "f4b4ec5fa3295c6c9fbb05bba82442209eb3a5c280e918439243c40ce00938e3"
    sha256 cellar: :any, arm64_linux:       "993d943db736c57be89b8b76cf0e6e20a167b66a2687fe92cbb6254fa6f146f2"
    sha256 cellar: :any, x86_64_linux:      "b9cf9bd16768c3a480a44b1b09cd87438bbafe61e07de7c5b26f0448b00f07ea"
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
