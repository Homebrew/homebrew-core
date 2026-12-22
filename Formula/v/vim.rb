class Vim < Formula
  desc "Vi 'workalike' with many additional features"
  homepage "https://www.vim.org/"
  # vim should only be updated once a day
  url "https://github.com/vim/vim/archive/refs/tags/v9.2.1569.tar.gz"
  sha256 "3a6c0e832c682c10023a383acc2ee48e5f38c081bea652f0e90a77b1dcfd8ed2"
  license "Vim"
  compatibility_version 1
  head "https://github.com/vim/vim.git", branch: "master"

  # The Vim repository contains thousands of tags and the `Git` strategy isn't
  # ideal in this context. This is an exceptional situation, so this checks the
  # first 10 tags using the GitHub tags feed (to minimize data transfer).
  livecheck do
    url "https://github.com/vim/vim/tags.atom"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :xml do |xml, regex|
      xml.get_elements("//title").map { |item| item.text[regex, 1] }
    end
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d9c69941ba67b9a29c0edb3ba522db91edfbd7b99682c48b0b62ad82f38a7f02"
    sha256 arm64_golden_gate: "5a0bb85ee61ee3c74c806e3c75412270da3cf7fd0f948413e788b5259895e7be"
    sha256 arm64_tahoe:       "0ade2ef764dd3016e514ef6bcfd5958725beb575f1f157a2597749d217773451"
    sha256 arm64_sequoia:     "82ebdc9aafe866d2863e6101ae86a10d04d895bba0b29700c0dcdb8b2992d88a"
    sha256 arm64_linux:       "492e2896d05741f878cc7b2d95bba8284a7d8ce4d3e251c9209a3a4cfbec3e1e"
    sha256 x86_64_linux:      "0c00272f1ce6aa4b53395c87bd2b0a96271705119d9c57a53911edf200462708"
  end

  depends_on "gettext" => :build
  depends_on "lua" => [:build, :test]
  depends_on "pkgconf" => :build
  depends_on "python@3.15" => [:build, :test]
  depends_on "ruby" => [:build, :test]
  depends_on "libsodium"
  depends_on "ncurses"
  depends_on "pixman"

  uses_from_macos "perl" => [:build, :test]

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "acl"
  end

  conflicts_with "ex-vi", because: "vim and ex-vi both install bin/ex and bin/view"
  conflicts_with "macvim", because: "vim and macvim both install vi* binaries"
  conflicts_with "vim-classic", because: "vim and vim-classic both install vi* binaries"

  def extra_deps = deps.build.select(&:test?)

  deny_network_access!

  def install
    ENV.prepend_path "PATH", python3.dirname

    # Allow dynamically loading formulae libraries when not linked
    extra_deps.each do |dep|
      extra_rpath = dep.opt_lib
      extra_rpath = rpath(target: extra_rpath) if OS.mac? # cannot use $ORIGIN
      ENV.append "LDFLAGS", "-Wl,-rpath,#{extra_rpath}"
    end

    # We specify HOMEBREW_PREFIX as the prefix to make vim look in the
    # the right place (HOMEBREW_PREFIX/share/vim/{vimrc,vimfiles}) for
    # system vimscript files. We specify the normal installation prefix
    # when calling "make install".
    perl_linkage = "=dynamic" unless OS.mac?
    system "./configure", "--prefix=#{HOMEBREW_PREFIX}",
                          "--mandir=#{man}",
                          "--enable-multibyte",
                          "--with-tlib=ncurses",
                          "--with-compiledby=Homebrew",
                          "--enable-cscope",
                          "--enable-terminal",
                          "--enable-pixman",
                          "--enable-perlinterp#{perl_linkage}",
                          "--enable-python3interp=dynamic",
                          "--enable-rubyinterp=dynamic",
                          "--disable-gui",
                          "--without-x",
                          "--enable-luainterp=dynamic",
                          "--with-lua-prefix=#{formula_opt_prefix("lua")}"
    system "make"
    # Parallel install could miss some symlinks
    # https://github.com/vim/vim/issues/1031
    ENV.deparallelize
    system "make", "install", "prefix=#{prefix}"
    bin.install_symlink "vim" => "vi"
  end

  def caveats
    dependency_names = extra_deps.map(&:name).join(", ")
    "Additional features can be enabled by installing: #{dependency_names}"
  end

  test do
    (testpath/"commands.vim").write <<~VIM
      :python3 import vim; vim.current.buffer[0] = 'hello python3'
      :ruby Vim::Buffer.current.append(0, 'hello ruby')
      :perl $curbuf->Append(0, "hello perl")
      :lua vim.buffer():insert("hello lua")
      :wq
    VIM
    system bin/"vim", "-T", "dumb", "-s", "commands.vim", "test.txt"
    assert_equal "hello perl\nhello ruby\nhello python3\nhello lua", File.read("test.txt").chomp
    features = shell_output("#{bin}/vim --version").split
    assert_includes features, "+gettext"
    assert_includes features, "+image"
    assert_includes features, "+image_popup"
    assert_includes features, "+sodium"
  end
end
