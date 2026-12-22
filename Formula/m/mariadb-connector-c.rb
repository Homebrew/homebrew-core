class MariadbConnectorC < Formula
  desc "MariaDB database connector for C applications"
  homepage "https://mariadb.org/download/?tab=connector&prod=connector-c"
  # TODO: Remove backward compatibility library symlinks on breaking version bump
  url "https://archive.mariadb.org/connector-c-3.4.12/mariadb-connector-c-3.4.12-src.tar.gz"
  mirror "https://fossies.org/linux/misc/mariadb-connector-c-3.4.12-src.tar.gz/"
  sha256 "212f15c99175e4b167c765576bec69f893809099957f78fca29b4f1b921c09d7"
  license "LGPL-2.1-or-later"
  compatibility_version 1
  head "https://github.com/mariadb-corporation/mariadb-connector-c.git", branch: "3.4"

  # The REST API may omit the newest major/minor versions unless the
  # `olderReleases` parameter is set to `true`.
  livecheck do
    url "https://downloads.mariadb.org/rest-api/connector-c/all-releases/?olderReleases=true"
    strategy :json do |json|
      json["releases"]&.map do |_, group|
        group["children"]&.map do |release|
          next if release["status"] != "stable"

          release["release_number"]
        end
      end&.flatten
    end
  end

  bottle do
    manifest_sha256 "f5a1eb8d100e49cd49153f26904b7f2b69d0cc42145df463cc89bd23b99f06c9"
    sha256 arm64_golden_gate: "efa7bf000a17303f9f17ee149c3cb8a1d6b3b3a08c48fb10323d23a7a482a273"
    sha256 arm64_tahoe:       "6c4b28976c4e4abc3185a98263814e4fbd433453302f3b66ec64dd8d2b48a4f0"
    sha256 arm64_sequoia:     "911bde343f369d228bd30831e9639acb34dd728f7dfa277146492aad35464a57"
    sha256 arm64_linux:       "3225f586eddf6fcc08e5bbc4d7922d161e84505f249de02bc20c3f0e916ddba9"
    sha256 x86_64_linux:      "cf1d1b9000558848ae8335147061a4ff8087990dcddb1898f8470f915114961c"
  end

  keg_only "it conflicts with mariadb"

  depends_on "cmake" => :build
  depends_on "openssl@4"
  depends_on "zstd"

  uses_from_macos "curl"
  uses_from_macos "krb5"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    rm_r "external"

    # -DINSTALL_* are relative to prefix
    args = %w[
      -DINSTALL_LIBDIR=lib
      -DINSTALL_MANDIR=share/man
      -DWITH_EXTERNAL_ZLIB=ON
      -DWITH_MYSQLCOMPAT=ON
      -DWITH_UNIT_TESTS=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Add mysql_config symlink for compatibility which simplifies building
    # some dependents. This is done in the full `mariadb` installation[^1]
    # but not in the standalone `mariadb-connector-c`.
    #
    # [^1]: https://github.com/MariaDB/server/blob/main/cmake/symlinks.cmake
    bin.install_symlink "mariadb_config" => "mysql_config"

    # Temporary symlinks for backwards compatibility.
    # TODO: Remove in future version update.
    (lib/"mariadb").install_symlink lib.glob(shared_library("*"))

    # TODO: Automatically compress manpages in brew
    Utils::Gzip.compress(*man3.glob("*.3"))
  end

  test do
    system bin/"mariadb_config", "--cflags"
  end
end
