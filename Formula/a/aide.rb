class Aide < Formula
  desc "File and directory integrity checker"
  homepage "https://aide.github.io/"
  url "https://github.com/aide/aide/releases/download/v0.19.6/aide-0.19.6.tar.gz"
  sha256 "8e7ac66ed002e79667edcbdc1ad6694f4b38a8926968367b9778919031091dbb"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "c86934cdf72ec3c1ae196b3be3fc5059cbb5d62127b423152de7916327a4e89c"
    sha256 cellar: :any, arm64_golden_gate: "1f5ffad1ab8122ed1b2ade1a70cef6d353a50f05af78c19aba92a942f5894082"
    sha256 cellar: :any, arm64_tahoe:       "395e40eb3a59d187ea01712d263cc20d04e18e7ddf330241c251dfde743af00e"
    sha256 cellar: :any, arm64_sequoia:     "a051c5a3211b8cd1119285e854ebee58eb93d56b34abcd7729f9c16e639f26af"
    sha256 cellar: :any, arm64_linux:       "c67099471dc7363fc2371a33095ea24da3e06a684c87ef656b34fac98e19fdf5"
    sha256 cellar: :any, x86_64_linux:      "adaeda9b9363892e3aa0a264b9df8fa045b04b5dad57f8e8d8535e2f7db9fc1f"
  end

  head do
    url "https://github.com/aide/aide.git", branch: "master"
    depends_on "autoconf" => :build
    depends_on "autoconf-archive" => :build
    depends_on "automake" => :build
    depends_on "bison" => :build
  end

  depends_on "pkgconf" => :build

  depends_on "libgcrypt"
  depends_on "libgpg-error"
  depends_on "pcre2"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # use sdk's strnstr instead
    ENV.append_to_cflags "-DHAVE_STRNSTR"

    system "sh", "./autogen.sh" if build.head?

    args = %W[
      --disable-static
      --with-zlib
      --sysconfdir=#{etc}
    ]

    args << if OS.mac?
      "--with-curl"
    else
      "--with-curl=#{Formula["curl"].prefix}"
    end

    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"aide.conf").write <<~EOS
      database_in = file:/var/lib/aide/aide.db
      database_out = file:/var/lib/aide/aide.db.new
      database_new = file:/var/lib/aide/aide.db.new
      gzip_dbout = yes
      report_summarize_changes = yes
      report_grouped = yes
      log_level = info
      database_attrs = sha256
      /etc p+i+u+g+sha256
    EOS
    system bin/"aide", "--config-check", "-c", "aide.conf"
  end
end
