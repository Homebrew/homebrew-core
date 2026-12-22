class Youtubeuploader < Formula
  desc "Scripted uploads to Youtube"
  homepage "https://github.com/porjo/youtubeuploader"
  url "https://github.com/porjo/youtubeuploader/archive/refs/tags/v1.26.0.tar.gz"
  sha256 "4cad1c09eb00321efc6b4e58642485d86948462f740eec0a0376a18008df920e"
  license "Apache-2.0"
  version_scheme 1
  head "https://github.com/porjo/youtubeuploader.git", branch: "master"

  # Upstream creates stable version tags (e.g., `23.03`) before a release but
  # the version isn't considered to be released until a corresponding release
  # is created on GitHub, so it's necessary to use the `GithubLatest` strategy.
  # https://github.com/porjo/youtubeuploader/issues/169
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b3c750f623267f3c7fa97fcf9b571e56b56c3cf244e10260a60e62bf5d315a7f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "44c745bb4658a5898cd304810e1fe3879520233874368994fa93a545770470a1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "44c745bb4658a5898cd304810e1fe3879520233874368994fa93a545770470a1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "44c745bb4658a5898cd304810e1fe3879520233874368994fa93a545770470a1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "75c1f56edaafcf7a6155db135a8e3ebe184a2b18e44123d16aa5836810ee6d9c"
    sha256 cellar: :any,                 x86_64_linux:      "df2b3ca60994635123002c6408a7fe20d71b0e2a1daaabdcc12cc01fe071561b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-s -X main.appVersion=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/youtubeuploader"
  end

  test do
    # Version
    assert_match version.to_s, shell_output("#{bin}/youtubeuploader -version")

    # OAuth
    (testpath/"client_secrets.json").write <<~JSON
      {
        "installed": {
          "client_id": "foo_client_id",
          "client_secret": "foo_client_secret",
          "redirect_uris": [
            "http://localhost:8080/oauth2callback",
            "https://localhost:8080/oauth2callback"
           ],
          "auth_uri": "https://accounts.google.com/o/oauth2/auth",
          "token_uri": "https://accounts.google.com/o/oauth2/token"
        }
      }
    JSON

    (testpath/"request.token").write <<~JSON
      {
        "access_token": "test",
        "token_type": "Bearer",
        "refresh_token": "test",
        "expiry": "2020-01-01T00:00:00.000000+00:00"
      }
    JSON

    output = shell_output("#{bin}/youtubeuploader -filename #{test_fixtures("test.m4a")} 2>&1", 1)
    assert_match 'oauth2: \"invalid_client\" \"The OAuth client was not found.\"', output
  end
end
