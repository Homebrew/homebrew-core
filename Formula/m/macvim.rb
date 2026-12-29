# Reference: https://github.com/macvim-dev/macvim/wiki/building
class Macvim < Formula
  desc "GUI for vim, made for macOS"
  homepage "https://macvim.org"
  url "https://github.com/macvim-dev/macvim/archive/refs/tags/release-184.tar.gz"
  version "9.2.1252"
  sha256 "af1467e2d4c360bb8934815ac31259918f25f32b4787aaf9955443f14dc58bbd"
  license "Vim"
  revision 1
  head "https://github.com/macvim-dev/macvim.git", branch: "master"

  # The stable Git tags use a `release-123` format and it's necessary to check
  # the GitHub release description to identify the Vim version from the
  # "Updated to Vim 1.2.3456" text.
  livecheck do
    url :stable
    regex(/Updated\s+to\s+Vim\s+v?(\d+(?:\.\d+)+)/i)
    strategy :github_latest do |json, regex|
      match = json["body"]&.match(regex)
      next if match.blank?

      match[1]
    end
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "856f686dd470bf36c21ae713524a12dcab8062a48b12f7f6580ea8eab1d7bbfd"
    sha256 cellar: :any, arm64_golden_gate: "df63c5832eca44927f8e535a0993feb075cb8832095efebfc66bf89985259ddf"
    sha256 cellar: :any, arm64_tahoe:       "68f31793e206594c13cea13ca4c6a735d8e323875b951dfc49a0f54dce482cfc"
    sha256 cellar: :any, arm64_sequoia:     "632324f9c37cad8cf3cd56e199bd54d08e7001044995735fce223fd649f7f0d7"
  end

  depends_on "gettext" => :build
  depends_on "libsodium" => :build
  depends_on "pixman" => :build
  depends_on "pkgconf" => :build
  depends_on xcode: :build # for xcodebuild
  depends_on "cscope"
  depends_on "lua"
  depends_on :macos
  depends_on "python@3.15"
  depends_on "ruby"

  conflicts_with "ex-vi", because: "both install `vi` and `view` binaries"
  conflicts_with "vim", "vim-classic", because: "both install vi* binaries"

  deny_network_access!

  def install
    # We don't want the deployment target to include the minor version on Big Sur and newer.
    # https://github.com/Homebrew/homebrew-core/issues/111693
    ENV["MACOSX_DEPLOYMENT_TARGET"] = MacOS.version

    # Backport the `configure` fix for detecting libsodium 1.0.23. The upstream commit
    # isn't used as a patch because it also changes the version that MacVim reports.
    # https://github.com/vim/vim/commit/95c7a7e8ba2ce2133f7c7ed0345e38eb2cd809ed
    if build.stable?
      inreplace "src/auto/configure", 'printf("%d", sodium_init());', "return sodium_init() == -1 ? 1 : 0;"
    end

    system "./configure", "--with-features=huge",
                          "--enable-multibyte",
                          "--enable-perlinterp",
                          "--enable-rubyinterp",
                          "--enable-tclinterp",
                          "--enable-terminal",
                          "--enable-pixman",
                          "--with-tlib=ncurses",
                          "--with-compiledby=Homebrew",
                          "--with-local-dir=#{HOMEBREW_PREFIX}",
                          "--enable-cscope",
                          "--enable-luainterp",
                          "--with-lua-prefix=#{formula_opt_prefix("lua")}",
                          "--enable-python3interp",
                          "--disable-sparkle",
                          "--with-macarchs=#{Hardware::CPU.arch}"
    system "make"

    # Sign with the correct runtime entitlements
    system "make", "-C", "src", "macvim-signed-adhoc"

    prefix.install "src/MacVim/build/Release/MacVim.app"
    %w[gvimtutor mvim vimtutor xxd].each { |e| bin.install_symlink prefix/"MacVim.app/Contents/bin/#{e}" }

    # Create MacVim vimdiff, view, ex equivalents
    executables = %w[mvimdiff mview mvimex gvim gvimdiff gview gvimex]
    executables += %w[vi vim vimdiff view vimex]
    executables.each { |e| bin.install_symlink "mvim" => e }

    # Reuse the upstream signing script and entitlements to re-sign the app
    # after install. Homebrew's bottle relocation re-signs the nested `Vim`
    # binary, which invalidates the bundle's code signature and breaks
    # launching `vim` on Intel
    # (https://github.com/Homebrew/homebrew-core/issues/296804).
    pkgshare.install "src/MacVim/MacVim.entitlements"
    libexec.install "src/MacVim/scripts/sign-developer-id"
    chmod 0755, libexec/"sign-developer-id"
  end

  post_install_steps do
    run "sign-developer-id",
        args: ["--adhoc", "{{prefix}}/MacVim.app", "{{pkgshare}}/MacVim.entitlements"],
        base: :libexec
  end

  test do
    # The app bundle must keep a valid code signature after Homebrew
    # relocates and re-signs nested binaries on install.
    assert_match "valid on disk",
                 shell_output("codesign --verify --deep --strict --verbose=2 #{prefix}/MacVim.app 2>&1")

    output = shell_output("#{bin}/mvim --version")
    features = output.split
    assert_includes features, "+gettext"
    assert_includes features, "+image"
    assert_includes features, "+image_popup"
    assert_includes features, "+ruby"
    assert_includes features, "+sodium"

    # Simple test to check if MacVim was linked to Homebrew's Python 3
    py3_exec_prefix = shell_output("#{python3}-config --exec-prefix")
    assert_match py3_exec_prefix.chomp, output
    (testpath/"commands.vim").write <<~VIM
      :python3 import vim; vim.current.buffer[0] = 'hello python3'
      :wq
    VIM
    system bin/"mvim", "-v", "-T", "dumb", "-s", "commands.vim", "test.txt"
    assert_equal "hello python3", (testpath/"test.txt").read.chomp
  end
end
