class Meilisearch < Formula
  desc "Ultra relevant, instant and typo-tolerant full-text search API"
  homepage "https://docs.meilisearch.com/"
  url "https://github.com/meilisearch/meilisearch/archive/refs/tags/v1.59.0.tar.gz"
  sha256 "633cd85f5148ab23fa69f4855db23a20c2f7e810f11a821543636ec85231773f"
  license "MIT"
  head "https://github.com/meilisearch/meilisearch.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a252431ba40249408c8af3ff9eada331327e5c92275f595a5fc31fb785177c21"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0bf8975ca0cb8b304a0a479b71f0734c95dd552dc74c076dd8600cc08e85d78b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f0a8307651f6424eddbf7c4563c0c0aa984ef06ba6d13bafd08deaf29195fded"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "221656ee48aeb55a7d466a0790c78ae681462907d1d5dc716398591858cba1f7"
    sha256 cellar: :any,                 arm64_linux:       "cf2c27d4e919b7c687091fa4858bd602262af257b7ad48e4432719684eaea234"
    sha256 cellar: :any,                 x86_64_linux:      "f963d96b8e497c5eda6941c95f7d802b5abffda0a464117fc9916b6db9a8ab39"
  end

  depends_on "rust" => :build

  # `:build` phase needs network access because of `lindera-ko-dic` crate
  deny_network_access! :postinstall

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/meilisearch")
  end

  service do
    run [opt_bin/"meilisearch", "--db-path", "#{var}/meilisearch/data.ms"]
    keep_alive false
    working_dir var
    log_path var/"log/meilisearch.log"
    error_log_path var/"log/meilisearch.log"
  end

  test do
    port = free_port
    with_test_process(bin/"meilisearch", "--http-addr", "127.0.0.1:#{port}") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused 127.0.0.1:#{port}/version")
      assert_match version.to_s, output
    end
  end
end
