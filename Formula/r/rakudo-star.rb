class RakudoStar < Formula
  desc "Rakudo compiler and commonly used packages"
  homepage "https://rakudo.org/"
  url "https://github.com/rakudo/star/releases/download/2026.11/rakudo-star-2026.11.tar.gz"
  sha256 "97d226d46c2d52bb32e7de125e0c817d08f4d61fedff1624dc8d805493074913"
  license "Artistic-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "7cc49609abc7957d1ea50051a35815bcc4074f3eb437269996cf88ac02565784"
    sha256 arm64_golden_gate: "52830b43b5ea24c92b4cfa09485e210da95282c4c6a3ab5e6b2f353cc8019895"
    sha256 arm64_tahoe:       "8ec9dec07bb4c270c8c0256ed7b502c3c008aa21323d1197009488291e329d70"
    sha256 arm64_sequoia:     "075539a36b060c32aa1f599c1bc736900ef434b68025a24291a697099a50fbbd"
    sha256 arm64_linux:       "46749dbae11c9d45c2675afc2bc9e6cc345283e755a40f6fd086c4b545f5f9a8"
    sha256 x86_64_linux:      "87bc1554d931591b82704996e08aaa21c2731126861e8e89b126125bd7d5701a"
  end

  depends_on "pkgconf" => :build
  depends_on "sqlite" => [:build, :test]
  depends_on "libtommath"
  depends_on "mimalloc"
  depends_on "openssl@4" => :no_linkage # for OpenSSL module, loaded by path
  depends_on "readline" => :no_linkage # for Readline module, loaded by path
  depends_on "zstd"

  uses_from_macos "perl" => :build
  uses_from_macos "libffi"
  uses_from_macos "libxml2"

  on_macos do
    depends_on "bash" => :build
    depends_on "libuv"
  end

  conflicts_with "moor", because: "both install `moar` binaries"
  conflicts_with "moarvm", "nqp", because: "rakudo-star currently ships with moarvm and nqp included"
  conflicts_with "rakudo"

  skip_clean "share/perl6/vendor/short"

  # TODO: Remove resource when module is fixed upstream, https://github.com/rakudo/star/pull/231
  resource "NativeHelpers::Blob" do
    url "https://github.com/raku-community-modules/NativeHelpers-Blob/archive/refs/tags/0.1.13.tar.gz"
    sha256 "037ca94630b54c52fe9194fe8175985142f658085d29fb26ebd89e8199488df1"
  end

  # Allow adding arguments via inreplace to unbundle libraries in MoarVM
  patch :DATA

  deny_network_access!

  def install
    rm_r("src/rakudo-star-modules/NativeHelpers-Blob")
    resource("NativeHelpers::Blob").stage("src/rakudo-star-modules/NativeHelpers-Blob")

    # Unbundle libraries in MoarVM
    moarvm_3rdparty = buildpath.glob("src/moarvm-*/MoarVM-*/3rdparty").first
    %w[dyncall libatomicops libtommath mimalloc].each { |dir| rm_r(moarvm_3rdparty/dir) }
    moarvm_configure_args = %W[
      --c11-atomics
      --has-libffi
      --has-libtommath
      --has-mimalloc
      --pkgconfig=#{formula_opt_bin("pkgconf")}/pkgconf
    ]
    # FIXME: brew `libuv` causes runtime failures on Linux, e.g.
    # "Cannot find method 'made' on object of type NQPMu"
    if OS.mac?
      moarvm_configure_args << "--has-libuv"
      rm_r(moarvm_3rdparty/"libuv")
    end
    inreplace "lib/actions/install.bash", "@@MOARVM_CONFIGURE_ARGS@@", moarvm_configure_args.join(" ")

    # Help Readline module find brew `readline` on Linux
    inreplace "src/rakudo-star-modules/Readline/lib/Readline.pm",
              %r{\((\n *)('/lib/x86_64-linux-gnu',)},
              "(\\1'#{formula_opt_lib("readline")}',\\1\\2"

    ENV.deparallelize # An intermittent race condition causes random build failures.

    # make install runs tests that can hang on sierra
    # set this variable to skip those tests
    ENV["NO_NETWORK_TESTING"] = "1"

    # Help DBIish module find sqlite shared library
    ENV["DBIISH_SQLITE_LIB"] = formula_opt_lib("sqlite")/shared_library("libsqlite3")

    # openssl module's brew --prefix openssl probe fails so set value here
    ENV["OPENSSL_PREFIX"] = dep("openssl").opt_prefix

    rm buildpath.glob("src/rakudo-star-modules/**/*.o")
    # Skip module tests probe for optional DB/client libraries and rely on the test block instead
    system "bin/rstar", "install", "-T", "-p", prefix.to_s

    # TODO: Remove once upstream stops caching build-only environment paths.
    # https://github.com/rakudo/star/issues/230
    # The generated module cache embeds the build environment, including Homebrew shims.
    rm_r share/"perl6/site/precomp"

    #  Installed scripts are now in share/perl/{site|vendor}/bin, so we need to symlink it too.
    bin.install_symlink (share/"perl6/vendor/bin").children.select(&:executable?)
    bin.install_symlink (share/"perl6/site/bin").children.select(&:executable?)
  end

  test do
    out = shell_output("#{bin}/raku -e 'loop (my $i = 0; $i < 10; $i++) { print $i }'")
    assert_equal "0123456789", out

    # Test OpenSSL module
    (testpath/"openssl.raku").write <<~PERL
      use OpenSSL::CryptTools;
      my $ciphertext = encrypt("brew".encode, :aes256, :iv(("0" x 16).encode), :key(('x' x 32).encode));
      print decrypt($ciphertext, :aes256, :iv(("0" x 16).encode), :key(('x' x 32).encode)).decode;
    PERL
    assert_equal "brew", shell_output("#{bin}/raku openssl.raku")

    # Test Readline module
    (testpath/"readline.raku").write <<~PERL
      use Readline;
      my $response = Readline.new.readline("test> ");
      print "[$response]";
    PERL
    assert_equal "test> brew\n[brew]", pipe_output("#{bin}/raku readline.raku", "brew\n", 0)

    # Test DBIish module
    (testpath/"sqlite.raku").write <<~PERL
      use DBIish;
      my $dbh = DBIish.connect("SQLite", :database<test.sqlite3>, :RaiseError);
      $dbh.execute("create table students (name text, age integer)");
      $dbh.execute("insert into students (name, age) values ('Bob', 14)");
      $dbh.execute("insert into students (name, age) values ('Sue', 12)");
      say $dbh.execute("select name from students order by age asc").allrows();
      $dbh.dispose;
    PERL
    assert_equal "([Sue] [Bob])\n", shell_output("#{bin}/raku sqlite.raku")
  end
end

__END__
--- a/lib/actions/install.bash
+++ b/lib/actions/install.bash
@@ -168,7 +168,7 @@ build_moarvm() {
 	fi
 
 	{
-		perl Configure.pl "$@" \
+		perl Configure.pl @@MOARVM_CONFIGURE_ARGS@@ "$@" \
 		&& make \
 		&& make install \
 		> "$logfile" \
