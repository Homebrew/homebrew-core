class Abricate < Formula
  desc "Find antimicrobial resistance and virulence genes in contigs"
  homepage "https://github.com/tseemann/abricate"
  url "https://github.com/tseemann/abricate/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "289047ffd8384b84ee553f85438690fde4e38efcae440730da9e13173896566b"
  license "GPL-2.0-only"
  head "https://github.com/tseemann/abricate.git", branch: "master"

  bottle do
    manifest_sha256 "fd56cbb26ee39d7abaffb2a8e2427512dc17e24be7b3142a1b6b43bb0cc1aa7b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1eef5c438e80be125abc851ee95f69ece83f458dc909453be814c2449858ae90"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d8865efc326adeb8042031f617df6ad9ef1cb1b24dc878dd10e17f26be5a70ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8865efc326adeb8042031f617df6ad9ef1cb1b24dc878dd10e17f26be5a70ef"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "d8865efc326adeb8042031f617df6ad9ef1cb1b24dc878dd10e17f26be5a70ef"
    sha256 cellar: :any_skip_relocation, sonoma:            "d8865efc326adeb8042031f617df6ad9ef1cb1b24dc878dd10e17f26be5a70ef"
    sha256 cellar: :any,                 arm64_linux:       "20e3a4d90a3dbd67e6b4fe3548218676fce7741f01e982713fec6513656264ff"
    sha256 cellar: :any,                 x86_64_linux:      "b4ef819c120ab370abff0153d18f5c4d8e8a2f6d9df63d5e69dd2ac0000161db"
  end

  deprecate! date: "2027-03-31", because: "needs deprecated `blast` which needs EOL `mbedtls@3`"

  depends_on "any2fasta"
  depends_on "bioperl"
  depends_on "blast"

  uses_from_macos "perl"
  uses_from_macos "unzip"

  # Perl dependencies originally installed via cpanminus.
  # For `JSON Path::Tiny List::MoreUtils LWP::Simple` and dependencies.
  # These are already installed in macOS perl.
  on_linux do
    resource "JSON" do
      url "https://cpan.metacpan.org/authors/id/I/IS/ISHIGAKI/JSON-4.12.tar.gz"
      sha256 "9a91c1ce0920c141c932bea0ed1dc7e9230e3a443b0da1c315b8086f1b3092cc"
    end

    resource "Path::Tiny" do
      url "https://cpan.metacpan.org/authors/id/D/DA/DAGOLDEN/Path-Tiny-0.152.tar.gz"
      sha256 "7a4f44d4ba238fea57064558a8615317f02795733bcd082a894d47d2ece0a080"
    end

    resource "List::MoreUtils::XS" do
      url "https://cpan.metacpan.org/authors/id/R/RE/REHSACK/List-MoreUtils-XS-0.430.tar.gz"
      sha256 "e8ce46d57c179eecd8758293e9400ff300aaf20fefe0a9d15b9fe2302b9cb242"
    end

    resource "Exporter::Tiny" do
      url "https://cpan.metacpan.org/authors/id/T/TO/TOBYINK/Exporter-Tiny-1.006003.tar.gz"
      sha256 "6499f09a6432cf87b133fb9580a8a9a9a6c566821346b1fdee95f7b64c0317b1"
    end

    resource "List::MoreUtils" do
      url "https://cpan.metacpan.org/authors/id/R/RE/REHSACK/List-MoreUtils-0.430.tar.gz"
      sha256 "63b1f7842cd42d9b538d1e34e0330de5ff1559e4c2737342506418276f646527"
    end

    resource "URI" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/URI-5.40.tar.gz"
      sha256 "ef5d2ef099a1a24a6e83ffe543de73337805d3d39c00b84fa205d725ad1a1b63"
    end

    resource "LWP::MediaTypes" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/LWP-MediaTypes-6.05.tar.gz"
      sha256 "abb2dcfbf069317fe65b098e3b2ad58c5eb33e9a839b9190cce6d371f8966cc1"
    end

    resource "Encode::Locale" do
      url "https://cpan.metacpan.org/authors/id/G/GA/GAAS/Encode-Locale-1.05.tar.gz"
      sha256 "176fa02771f542a4efb1dbc2a4c928e8f4391bf4078473bd6040d8f11adb0ec1"
    end

    resource "Time::Zone" do
      url "https://cpan.metacpan.org/authors/id/A/AT/ATOOMIC/TimeDate-2.40.tar.gz"
      sha256 "c896ea5f201836334cb426eb1dcc15c3285829f921add6c76795b8b8405eab1f"
    end

    resource "HTTP::Date" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTTP-Date-6.08.tar.gz"
      sha256 "b57d80ca6d821c6949ca48b27467d45aba7a9c77346562306facca781a003e44"
    end

    resource "IO::HTML" do
      url "https://cpan.metacpan.org/authors/id/C/CJ/CJM/IO-HTML-1.004.tar.gz"
      sha256 "c87b2df59463bbf2c39596773dfb5c03bde0f7e1051af339f963f58c1cbd8bf5"
    end

    resource "HTTP::Request" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTTP-Message-7.04.tar.gz"
      sha256 "699f3350dbb7bd8fdc9f3b013b0c91b7c059783708443e39bc395fa33352f006"
    end

    resource "HTML::Tagset" do
      url "https://cpan.metacpan.org/authors/id/P/PE/PETDANCE/HTML-Tagset-3.24.tar.gz"
      sha256 "eb89e145a608ed1f8f141a57472ee5f69e67592a432dcd2e8b1dbb445f2b230b"
    end

    resource "HTML::HeadParser" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTML-Parser-3.87.tar.gz"
      sha256 "04342b30b3b1675041b28cfecb693a3d3a0c051587cc40b746a7f9a72a7e3b8a"
    end

    resource "Try::Tiny" do
      url "https://cpan.metacpan.org/authors/id/E/ET/ETHER/Try-Tiny-0.32.tar.gz"
      sha256 "ef2d6cab0bad18e3ab1c4e6125cc5f695c7e459899f512451c8fa3ef83fa7fc0"
    end

    resource "HTTP::Cookies" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/HTTP-Cookies-6.12.tar.gz"
      sha256 "4e460c4bae76285bfc726f641349402fc9038fcd9ca0f33346bec036d73876b8"
    end

    resource "File::Listing" do
      url "https://cpan.metacpan.org/authors/id/P/PL/PLICEASE/File-Listing-6.16.tar.gz"
      sha256 "189b3a13fc0a1ba412b9d9ec5901e9e5e444cc746b9f0156d4399370d33655c6"
    end

    resource "WWW::RobotRules" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/WWW-RobotRules-6.03.tar.gz"
      sha256 "8522b532935a11bfa688c2e113bac66729df4851be50c2c26d4b06f45fade472"
    end

    resource "HTTP::Negotiate" do
      url "https://cpan.metacpan.org/authors/id/G/GA/GAAS/HTTP-Negotiate-6.01.tar.gz"
      sha256 "1c729c1ea63100e878405cda7d66f9adfd3ed4f1d6cacaca0ee9152df728e016"
    end

    resource "Net::HTTP" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/Net-HTTP-6.24.tar.gz"
      sha256 "290ed9a97b05c7935b048e6d2a356035871fca98ad72c01c5961726adf85c83c"
    end

    resource "LWP::Simple" do
      url "https://cpan.metacpan.org/authors/id/O/OA/OALDERS/libwww-perl-6.83.tar.gz"
      sha256 "e75f0fa9d3c6f0daf5a5a72fa9f8b1c9c0d23e3a84a8522ccb4f835232b95505"
    end

    resource "Clone" do
      url "https://cpan.metacpan.org/authors/id/A/AT/ATOOMIC/Clone-0.53.tar.gz"
      sha256 "2ca900d6806fa5df15d3a90cfe4c3551378cc6789fb272d51a8e5d527c89ea26"
    end
  end

  deny_network_access!

  def install
    ENV.prepend_path "PERL5LIB", formula_opt_libexec("bioperl")/"lib/perl5"

    if OS.linux?
      ENV.prepend_create_path "PERL5LIB", libexec/"perl5/lib/perl5"
      ENV["PERL_MM_USE_DEFAULT"] = "1"

      resources.each do |r|
        r.stage do
          system "perl", "Makefile.PL", "INSTALL_BASE=#{libexec}/perl5"
          system "make", "install"
        end
      end
    end

    prefix.install "bin"
    libexec.install Dir["*"]
    bin.env_script_all_files libexec/"bin", PERL5LIB: ENV["PERL5LIB"]
  end

  post_install_steps do
    run "abricate", args: ["--setupdb"], base: :bin
  end

  test do
    assert_match "resfinder", shell_output("#{bin}/abricate --list 2>&1")
    assert_match "--db", shell_output("#{bin}/abricate --help")
    assert_match "OK", shell_output("#{bin}/abricate --check 2>&1")
    assert_match "download", shell_output("#{bin}/abricate-get_db --help 2>&1")
    cp_r libexec/"test", testpath
    assert_match "penicillinase repressor BlaI", shell_output("#{bin}/abricate --fofn test/fofn.txt")
  end
end
