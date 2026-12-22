class GitSvn < Formula
  desc "Bidirectional operation between a Subversion repository and Git"
  homepage "https://git-scm.com"
  url "https://mirrors.edge.kernel.org/pub/software/scm/git/git-2.98.0.tar.xz"
  sha256 "e47d8a27b093a7f1c3bb7dd0b11af9a9f187b14b62349033f45e7e3c7ad15725"
  license "GPL-2.0-or-later"
  head "https://github.com/git/git.git", branch: "master"

  livecheck do
    formula "git"
  end

  bottle do
    manifest_sha256 "83bae62a16c407b428a71cf88d9adfe07143101eb2bc667bccd1de01702a02fa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e6b3350c077b2b3efdc37c2f6635ac4679dba6635c51047daa9679eeceb76954"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e6b3350c077b2b3efdc37c2f6635ac4679dba6635c51047daa9679eeceb76954"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e6b3350c077b2b3efdc37c2f6635ac4679dba6635c51047daa9679eeceb76954"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "25b296a5204cd2f32aee0c9a2b2a92604af55998af89709c7747ca226bce2af8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f0418474267a91fe1aae764a98c2f91754e4b0204169d25bbe2dc85e1d50d8b7"
  end

  depends_on "git"
  depends_on "subversion"

  uses_from_macos "perl"

  deny_network_access!

  def install
    perl = DevelopmentTools.locate("perl")
    perl_version, perl_short_version = Utils.safe_popen_read(perl, "-e", "print $^V")
                                            .match(/v((\d+\.\d+)(?:\.\d+)?)/).captures

    ENV["PERL_PATH"] = perl
    subversion = Formula["subversion"]
    arch = Hardware::CPU.arm? ? "aarch64" : Hardware::CPU.arch
    os_tag = OS.mac? ? "darwin-thread-multi-2level" : "#{arch}-linux-thread-multi"
    ENV["PERLLIB_EXTRA"] = subversion.opt_lib/"perl5/site_perl"/perl_version/os_tag
    if OS.mac?
      ENV["PERLLIB_EXTRA"] += ":" + %W[
        #{MacOS.active_developer_dir}
        /Library/Developer/CommandLineTools
        /Applications/Xcode.app/Contents/Developer
      ].uniq.map do |p|
        "#{p}/Library/Perl/#{perl_short_version}/darwin-thread-multi-2level"
      end.join(":")
    end

    args = %W[
      prefix=#{prefix}
      perllibdir=#{Formula["git"].opt_share}/perl5
      SCRIPT_PERL=git-svn.perl
    ]

    mkdir libexec/"git-core"
    system "make", "install-perl-script", *args

    bin.install_symlink libexec/"git-core/git-svn"
  end

  test do
    system "svnadmin", "create", "repo"

    url = "file://#{testpath}/repo"
    text = "I am the text."
    log = "Initial commit"

    system "svn", "checkout", url, "svn-work"
    (testpath/"svn-work").cd do |current|
      (current/"text").write text
      system "svn", "add", "text"
      system "svn", "commit", "-m", log
    end

    system "git", "svn", "clone", url, "git-work"
    (testpath/"git-work").cd do |current|
      assert_equal text, (current/"text").read
      assert_match log, pipe_output("git log --oneline")
    end
  end
end
