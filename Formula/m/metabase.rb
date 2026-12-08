class Metabase < Formula
  desc "Business intelligence report server"
  homepage "https://www.metabase.com/"
  url "https://downloads.metabase.com/v0.65.9/metabase.jar"
  sha256 "fbe79879c90b54deda24ba653d2481bbc7397f2a20e5f75eb812dd5b520e991c"
  license "AGPL-3.0-only"

  # The first-party download page only provides an unversioned link to the
  # latest OSS jar file. We check the "latest" GitHub release, as the release
  # body text contains a versioned link to the OSS jar file.
  livecheck do
    url "https://github.com/metabase/metabase.git"
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bacf0ece945a9d75e5b7233dad09ef65ff89eb09f56164407aae95226d9e626b"
    sha256 cellar: :any_skip_relocation, all: "843e02d1f99dca5cf5c46f1ec26379306e52241317ddac098e3e2b66327ac24e"
  end

  depends_on "openjdk"

  def install
    libexec.install "metabase.jar"
    bin.write_jar_script libexec/"metabase.jar", "metabase"
  end

  service do
    run opt_bin/"metabase"
    keep_alive true
    require_root true
    working_dir var/"metabase"
    log_path var/"metabase/server.log"
    error_log_path File::NULL
  end

  test do
    system bin/"metabase", "migrate", "up"
  end
end
