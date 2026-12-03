class Metabase < Formula
  desc "Business intelligence report server"
  homepage "https://www.metabase.com/"
  url "https://downloads.metabase.com/v0.65.7/metabase.jar"
  sha256 "ad839118f7e3889994b6ecdffc30aa936ae245ef431b7685f17b74b17b50d251"
  license "AGPL-3.0-only"

  # The first-party download page only provides an unversioned link to the
  # latest OSS jar file. We check the "latest" GitHub release, as the release
  # body text contains a versioned link to the OSS jar file.
  livecheck do
    url "https://github.com/metabase/metabase.git"
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "81e2a9d13b72728431f7ce8fb68c01d2b69f455d874b9fc14dbb9710349463c6"
    sha256 cellar: :any_skip_relocation, all: "c1a331cc519a3633090e6cf45034566a46408eba6b4327fc698a652cdc5b768f"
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
