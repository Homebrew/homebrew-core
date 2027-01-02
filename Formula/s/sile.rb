class Sile < Formula
  desc "Modern typesetting system inspired by TeX"
  homepage "https://sile-typesetter.org"
  url "https://github.com/sile-typesetter/sile/releases/download/v0.15.13/sile-0.15.13.tar.zst"
  sha256 "5e97c19651aff710687b93292d5361cb411652094bcc8c62c811c19f7a81464b"
  license "MIT"
  revision 2

  bottle do
    manifest_sha256 "722a96d6495f04e25475c6d37383272903bbfc396c5b90eac1af1f2bd87de94d"
    sha256 cellar: :any, arm64_golden_gate: "6baa65b3fcb48d8828020ae75be7734b163b1f0963d042b8cc09d71bb9c58cc0"
    sha256 cellar: :any, arm64_tahoe:       "4e0c9f6178705ed8f01a737897b6636ef16f8a8394c5664bf3fe51ffee476665"
    sha256 cellar: :any, arm64_sequoia:     "f9ac136a135208e8efdaef97e73dfafd181358aeeeb492895014e49a3e38e4bd"
    sha256 cellar: :any, arm64_linux:       "04f08617992212e660ef40372992b8e2a8c7271fd64e352565766b5b48c74d49"
    sha256 cellar: :any, x86_64_linux:      "8092b516ded548fc5da6e997fa9291d50b4e066a986409f6c6d3be9419f5e3f9"
  end

  head do
    url "https://github.com/sile-typesetter/sile.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "poppler" => :build
  depends_on "rust" => :build

  depends_on "fontconfig"
  depends_on "harfbuzz"
  depends_on "icu4c@79"
  depends_on "libpng"
  depends_on "luajit"
  depends_on "luarocks"
  depends_on "openssl@4"

  uses_from_macos "jq" => :build, since: :sequoia
  uses_from_macos "unzip" => :build
  uses_from_macos "expat"

  on_macos do
    depends_on "freetype"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  resource "compat53" do
    url "https://luarocks.org/manifests/lunarmodules/compat53-0.14.4-1.rockspec"
    sha256 "80b4929c84eae8c00b4bca49a7d049d27d7e89cf3aefeb37cd7dc5f3cc725005"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"compat53 == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "linenoise" do
    url "https://luarocks.org/manifests/hoelzro/linenoise-0.9-1.rockspec"
    sha256 "e4f942e0079092993832cf6e78a1f019dad5d8d659b9506692d718d0c0432c72"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"linenoise == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "lpeg" do
    url "https://luarocks.org/manifests/gvvaughan/lpeg-1.1.0-2.src.rock"
    sha256 "836d315b920a5cdd62e21786c6c9fad547c4faa131d5583ebca64f0b6595ee76"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"lpeg == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "loadkit" do
    url "https://luarocks.org/manifests/leafo/loadkit-1.1.0-1.src.rock"
    sha256 "6a631cb08a78324cb5f92b1cb8e2f59502d7113407d0d9b0d95045d8a4febccb"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"loadkit == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "lua_cliargs" do
    url "https://luarocks.org/manifests/lunarmodules/lua_cliargs-3.0.2-1.src.rock"
    sha256 "a2dfbd3f0236eaf4b0421dbd06a631d92b550335eb263b7283e1161a6e90d92e"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"lua_cliargs == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "lua-zlib" do
    url "https://luarocks.org/manifests/brimworks/lua-zlib-1.3-0.rockspec"
    sha256 "8806be122f5621a657078e8038c7c4ff58720aedcb21da8fdd2b01304981b31a"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"lua-zlib == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  # This resource cannot be updated
  # Ref: https://github.com/Homebrew/homebrew-core/pull/128136#issuecomment-1505583956
  resource "luaexpat" do
    url "https://luarocks.org/manifests/lunarmodules/luaexpat-1.4.1-1.src.rock"
    sha256 "b2b31f62fd09252d7ec0218d083cf9b8d9fc6a20f4594559f96649beee172233"
  end

  # depends on lpeg
  resource "luaepnf" do
    url "https://luarocks.org/manifests/siffiejoe/luaepnf-0.3-2.src.rock"
    sha256 "7abbe5888abfa183878751e4010239d799e0dfca6139b717f375c26292876f07"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"luaepnf == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "luafilesystem" do
    url "https://luarocks.org/manifests/hisham/luafilesystem-1.8.0-1.src.rock"
    sha256 "576270a55752894254c2cba0d49d73595d37ec4ea8a75e557fdae7aff80e19cf"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"luafilesystem == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "luarepl" do
    url "https://luarocks.org/manifests/hoelzro/luarepl-0.10-1.rockspec"
    sha256 "a3a16e6e5e84eb60e2a5386d3212ab37c472cfe3110d75642de571a29da4ed8b"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"luarepl == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "luasocket" do
    url "https://luarocks.org/manifests/lunarmodules/luasocket-3.1.0-1.src.rock"
    sha256 "f4a207f50a3f99ad65def8e29c54ac9aac668b216476f7fae3fae92413398ed2"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"luasocket == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  # depends on luasocket
  resource "luasec" do
    url "https://luarocks.org/manifests/brunoos/luasec-1.3.2-1.src.rock"
    sha256 "f93bf9927bd34a5d4f897f4488b285a12bee89c0e7d54b3b36dfcbf43a7ad4e5"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"luasec == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  # depends on luafilesystem
  resource "penlight" do
    url "https://luarocks.org/manifests/tieske/penlight-1.14.0-3.src.rock"
    sha256 "84e4d23126694a57997d5499490023468190a4b14a64931da61de627ce4fe0c2"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"penlight == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  # depends on penlight
  resource "cldr" do
    url "https://luarocks.org/manifests/alerque/cldr-0.3.0-0.src.rock"
    sha256 "2efc94c10b659ab1009dc191f1694bd332c34379f87f4dd21f827d0e6948ed6d"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"cldr == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  # depends on cldr, luaepnf, penlight
  resource "fluent" do
    url "https://luarocks.org/manifests/alerque/fluent-0.2.0-0.src.rock"
    sha256 "ea915c689dfce2a7ef5551eb3c09d4620bae60a51c20d48d85c14b69bf3f28ba"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"fluent == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  # depends on luafilesystem, penlight
  resource "cassowary" do
    url "https://luarocks.org/manifests/simoncozens/cassowary-2.3.2-1.src.rock"
    sha256 "2d3c3954eeb8b5da1d7b1b56c209ed3ae11d221220967c159f543341917ce726"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"cassowary == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "luautf8" do
    url "https://luarocks.org/manifests/xavier-wang/luautf8-0.1.6-1.src.rock"
    sha256 "37901bc127c4afe9f611bba58af7b12eda6599fc270e1706e2f767807dfacd82"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"luautf8 == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  resource "vstruct" do
    url "https://luarocks.org/manifests/deepakjois/vstruct-2.1.1-1.src.rock"
    sha256 "fcfa781a72b9372c37ee20a5863f98e07112a88efea08c8b15631e911bc2b441"

    livecheck do
      url "https://raw.githubusercontent.com/sile-typesetter/sile/refs/tags/v#{LATEST_VERSION}/sile.rockspec.in"
      regex(/"vstruct == v?(\d+(?:[.-]\d+)+)"/i)
    end
  end

  # `luarocks unpack` needs network access
  allow_network_access! :build

  def install
    lua = "luajit"
    luaversion = "5.1"
    luapath = libexec/"vendor"

    paths = %W[
      #{luapath}/share/lua/#{luaversion}/?.lua
      #{luapath}/share/lua/#{luaversion}/?/init.lua
      #{luapath}/share/lua/#{luaversion}/lxp/?.lua
    ]

    ENV["LUA_PATH"] = "#{paths.join(";")};;"
    ENV["LUA_CPATH"] = "#{luapath}/lib/lua/#{luaversion}/?.so;;"

    ENV.prepend "CPPFLAGS", "-I#{formula_opt_include(lua)}/luajit-2.1"
    ENV.prepend "LDFLAGS", "-L#{formula_opt_lib(lua)}"

    if OS.mac?
      zlib_dir = expat_dir = "#{MacOS.sdk_path}/usr"
    else
      zlib_dir = formula_opt_prefix("zlib-ng-compat")
      expat_dir = formula_opt_prefix("expat")
    end

    openssl_prefix = dep("openssl").opt_prefix
    luarocks_args = %W[
      ZLIB_DIR=#{zlib_dir}
      EXPAT_DIR=#{expat_dir}
      OPENSSL_DIR=#{openssl_prefix}
      --tree=#{luapath}
      --lua-dir=#{formula_opt_prefix(lua)}
    ]

    resources.each do |r|
      r.stage do
        rock = Pathname.pwd.children(false).first
        unpack_dir = Utils.safe_popen_read("luarocks", "unpack", rock).split("\n")[-2]
        spec = "#{r.name}-#{r.version}.rockspec"
        cd(unpack_dir) { system "luarocks", "make", *luarocks_args, spec }
      end
    end

    configure_args = %W[
      FCMATCH=true
      --disable-silent-rules
      --disable-static
      --disable-embeded-resources
      --with-system-lua-sources
      --with-system-luarocks
      --with-vendored-luarocks-dir=#{luapath}
    ]

    system "./bootstrap.sh" if build.head?
    system "./configure", *configure_args, *std_configure_args
    system "make"
    system "make", "install"
  end

  def caveats
    <<~EOS
      By default SILE uses the font Gentium Plus to render all documents that do not specifically call for something else. If this font is not available on your system you may encounter errors. Of lower priority depending on your use case, the math typesetting package defaults to using Libertinus Math and the default monospace font is Hack.

      These fonts can be installed via Homebrew:
        brew install --cask font-gentium-plus
        brew install --cask font-libertinus
        brew install --cask font-hack

      Alternatively you can download and install the fonts yourself:
        https://software.sil.org/gentium/
        https://github.com/alerque/libertinus
        https://sourcefoundry.org/hack/
    EOS
  end

  test do
    assert_match "SILE #{version.to_s.match(/\d\.\d\.\d/)}", shell_output("#{bin}/sile --version")
  end
end
