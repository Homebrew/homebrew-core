class Abcde < Formula
  desc "Better CD Encoder"
  homepage "https://abcde.einval.com"
  url "https://abcde.einval.com/download/abcde-2.9.3.tar.gz"
  sha256 "046cd0bba78dd4bbdcbcf82fe625865c60df35a005482de13a6699c5a3b83124"
  license "GPL-2.0-or-later"
  revision 1
  head "https://git.einval.com/git/abcde.git", branch: "master"

  livecheck do
    url "https://abcde.einval.com/download/"
    regex(/href=.*?abcde[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "be8bfade2320b7901f346102668e8387db1c938a13dd55442e9cb87d893af8f1"
    sha256 cellar: :any, arm64_golden_gate: "92abcdf71639e367f27b116ee34ccd557d9347d833c52c4d0b2089b8ecd666da"
    sha256 cellar: :any, arm64_tahoe:       "313c11756ef1839ecd9829edd54028def430ef8c80d5fc1e2b03a9b9dd51eea2"
    sha256 cellar: :any, arm64_sequoia:     "b3bd5f551deccac023f0a925ce22a11f82406c16da71d457c0a70d590c41b6e6"
    sha256 cellar: :any, arm64_linux:       "13dbacd41a5411d94beefa5ce63242bf2e9389aeee3c146dd7d2978e05243b8a"
    sha256 cellar: :any, x86_64_linux:      "52a5b9c2e76684b7cafe83f325e6a8d78062dd242a6fb81d9bcbdb6eab74f043"
  end

  # use deprecated glyr,
  # no new commits over the last four years and no new commits over the past six years
  deprecate! date: "2025-12-08", because: :unmaintained
  disable! date: "2026-12-08", because: :unmaintained

  depends_on "pkgconf" => :build

  depends_on "cdrtools"
  depends_on "eye-d3"
  depends_on "flac"
  depends_on "glyr"
  depends_on "lame"
  depends_on "libdiscid"
  depends_on "mkcue"
  depends_on "perl"
  depends_on "vorbis-tools"

  resource "MusicBrainz::DiscID" do
    url "https://cpan.metacpan.org/authors/id/N/NJ/NJH/MusicBrainz-DiscID-0.06.tar.gz"
    sha256 "ba0b6ed09897ff563ba59872ee93715bef37157515b19b7c6d6f286e6548ecab"
  end

  resource "WebService::MusicBrainz" do
    url "https://cpan.metacpan.org/authors/id/B/BF/BFAIST/WebService-MusicBrainz-1.0.5.tar.gz"
    sha256 "523b839968206c5751ea9ee670c7892c8c3be0f593aa591a00c0315468d09099"
  end

  resource "Mojo::Base" do
    url "https://cpan.metacpan.org/authors/id/S/SR/SRI/Mojolicious-8.64.tar.gz"
    sha256 "547a2c592e30ab5f22e42af9a84982b5cd699553f51226b6ed9524b4b7f4b24d"
  end

  deny_network_access!

  def install
    ENV.prepend_create_path "PERL5LIB", libexec/"lib/perl5"

    resources.each do |r|
      r.stage do
        if r.name == "MusicBrainz::DiscID"
          # https://github.com/njh/perl-musicbrainz-discid/issues/10
          inreplace "DiscID.xs",
                    "discid_put( disc, first_track, sectors, offsets ... )",
                    "discid_put( disc, first_track, sectors, offsets, ... )"
        end
        system "perl", "Makefile.PL", "INSTALL_BASE=#{libexec}"
        system "make", "install"
      end
    end

    inreplace "abcde-musicbrainz-tool", "#!/usr/bin/perl", "#!/usr/bin/env perl"

    system "make", "install", "prefix=#{prefix}", "sysconfdir=#{etc}"

    bin.env_script_all_files(libexec/"bin", PERL5LIB: ENV["PERL5LIB"])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/abcde -v")
  end
end
