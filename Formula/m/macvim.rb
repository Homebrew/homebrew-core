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
    rebuild 1
    manifest_sha256 "5c119afc71ad5ab3698f12c5aacc5788d8d384af818f3769cad2354b4fb3f6e9"
    sha256 cellar: :any, arm64_golden_gate: "f2f13a2bb108ffe8e8281820d2e2b9ac641489a8aded2352d9f892cf536185ab"
    sha256 cellar: :any, arm64_tahoe:       "16a84d9edbeedbf55e50b12d90223a1fad4c22409efca5343b445774a578b94a"
    sha256 cellar: :any, arm64_sequoia:     "a93738f621fd00bea932038d17aed2acbfeb34a8d2f078e5c2e456590de630bd"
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
