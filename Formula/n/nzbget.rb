class Nzbget < Formula
  desc "Binary newsgrabber for nzb files"
  homepage "https://nzbget.com"
  license "GPL-2.0-or-later"
  revision 1
  head "https://github.com/nzbgetcom/nzbget.git", branch: "develop"

  stable do
    url "https://github.com/nzbgetcom/nzbget/archive/refs/tags/v26.3.tar.gz"
    sha256 "3a6a2a7c8bf5e7156dacb563e76d65df4aa53390e24040115c4406771ec3a19b"

    # Apply Gentoo patch to avoid network access.
    # Next release uses FetchContent which avoids needing patch.
    patch do
      url "https://raw.githubusercontent.com/gentoo/gentoo/bbb548c747d4f72f45353a9c46f8c133c349df1e/net-nntp/nzbget/files/nzbget-26.3-build-with-par2-turbo-offline.patch"
      sha256 "a94ba47b969fc2c72bce572ddca851ada484f23cf2819092cd70cb5460d0069c"
      type :unofficial
    end
    patch do
      url "https://raw.githubusercontent.com/gentoo/gentoo/bbb548c747d4f72f45353a9c46f8c133c349df1e/net-nntp/nzbget/files/nzbget-26.3-build-with-rapidyenc-offline.patch"
      sha256 "af0647445c9c6810f0420de745dfa928c6a0160cf01476e84121eb26f022bc5c"
      type :unofficial
    end

    # Backport const-correctness changes from
    # https://github.com/nzbgetcom/nzbget/commit/f81d3f4de58fbfae9e0657a7eb3041ff6ab5adfd
    patch :DATA
  end

  bottle do
    manifest_sha256 "85880603ab3719de1064747e02b67156f84e437f52c240fa36170b0aea62c4fe"
    sha256 cellar: :any, arm64_golden_gate: "869cb79aab3bc3bfa23c7b1d0dd113efa15f5eee797549bb0f5405b9b5af7a14"
    sha256 cellar: :any, arm64_tahoe:       "e7b94e39ca2ef378fe77929a7689aa77affadf512a0b6f1066195af957b06941"
    sha256 cellar: :any, arm64_sequoia:     "987ada819994b1994a91f6240814395dfef1193ac5e9d5c6bf852bdc102f5b3c"
    sha256 cellar: :any, arm64_linux:       "480b012c5ce95e910ad821155f4cb69c410f2cf8182ba0831cd65c3bbd02feff"
    sha256 cellar: :any, x86_64_linux:      "c26b9e91cb7dbb3c6fbcffe8c8dcfefc5e25a01102a569750a3dc3b3a9f315be"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "openssl@4"
  depends_on "sevenzip"

  uses_from_macos "libxml2"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  resource "par2-turbo" do
    url "https://github.com/nzbgetcom/par2cmdline-turbo/archive/refs/tags/v1.4.0-20260803.tar.gz"
    sha256 "5e2b31367cc1e5533bc4e84d2b9b84851bbb5c9f97b8feff52e70b0dbcf7a749"

    livecheck do
      url "https://raw.githubusercontent.com/nzbgetcom/nzbget/refs/tags/v#{LATEST_VERSION}/cmake/par2-turbo.cmake"
      regex(/set\(PAR2_TURBO_VERSION_TAG\s+["']?v?(\d+(?:[._-]\d+)+)["']?\)/i)
    end
  end

  resource "rapidyenc" do
    url "https://github.com/nzbgetcom/rapidyenc/archive/refs/tags/v1.1.1-20260821.tar.gz"
    sha256 "2730c1c53b2bdb7d7dd389410412e358cc5b01c3508cce95caa9fa81465df081"

    livecheck do
      url "https://raw.githubusercontent.com/nzbgetcom/nzbget/refs/tags/v#{LATEST_VERSION}/cmake/rapidyenc.cmake"
      regex(/set\(RAPIDYENC_VERSION_TAG\s+["']?v?(\d+(?:[._-]\d+)+)["']?\)/i)
    end
  end

  allow_network_access! :test

  def install
    resources.each { |r| r.stage(r.name) }

    if build.head?
      args = %W[
        -DFETCHCONTENT_SOURCE_DIR_PAR2_TURBO=#{buildpath}/par2-turbo
        -DFETCHCONTENT_SOURCE_DIR_RAPIDYENC=#{buildpath}/rapidyenc
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    inreplace "nzbget.conf" do |s|
      if OS.mac?
        # Set upstream's recommended values for file systems without
        # sparse-file support (e.g., HFS+); see Homebrew/homebrew-core#972
        s.gsub! "DirectWrite=yes", "DirectWrite=no"
        s.gsub! "ArticleCache=0", "ArticleCache=700"
      end

      # Update 7z cmd to match homebrew binary
      s.gsub! "SevenZipCmd=7z", "SevenZipCmd=7zz"
    end

    etc.install "nzbget.conf"
  end

  service do
    run [opt_bin/"nzbget", "-c", HOMEBREW_PREFIX/"etc/nzbget.conf", "-s", "-o", "OutputMode=Log",
         "-o", "ConfigTemplate=#{HOMEBREW_PREFIX}/share/nzbget/nzbget.conf",
         "-o", "WebDir=#{HOMEBREW_PREFIX}/share/nzbget/webui"]
    keep_alive true
    environment_variables PATH: "#{HOMEBREW_PREFIX}/bin:/usr/bin:/bin:/usr/sbin:/sbin"
  end

  test do
    (testpath/"downloads/dst").mkpath
    # Start nzbget as a server in daemon-mode
    system bin/"nzbget", "-D", "-c", etc/"nzbget.conf"
    # Query server for version information
    system bin/"nzbget", "-V", "-c", etc/"nzbget.conf"
    # Shutdown server daemon
    system bin/"nzbget", "-Q", "-c", etc/"nzbget.conf"
  end
end

__END__
diff --git a/daemon/connect/TlsSocket.cpp b/daemon/connect/TlsSocket.cpp
index 686032984..241832ddd 100644
--- a/daemon/connect/TlsSocket.cpp
+++ b/daemon/connect/TlsSocket.cpp
@@ -258,11 +258,11 @@ bool TlsSocket::ValidateCert()
 		if (common_name_loc >= 0)
 		{
 			// Extract the CN field
-			X509_NAME_ENTRY* common_name_entry = X509_NAME_get_entry(X509_get_subject_name(cert.get()), common_name_loc);
+			const X509_NAME_ENTRY* common_name_entry = X509_NAME_get_entry(X509_get_subject_name(cert.get()), common_name_loc);
 			if (common_name_entry != nullptr)
 			{
 				// Convert the CN field to a C string
-				ASN1_STRING* common_name_asn1 = X509_NAME_ENTRY_get_data(common_name_entry);
+				const ASN1_STRING* common_name_asn1 = X509_NAME_ENTRY_get_data(common_name_entry);
 				if (common_name_asn1 != nullptr)
 				{
 					certHost = ASN1_STRING_get0_data(common_name_asn1);
