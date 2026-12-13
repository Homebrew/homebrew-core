class Meilisearch < Formula
  desc "Ultra relevant, instant and typo-tolerant full-text search API"
  homepage "https://docs.meilisearch.com/"
  url "https://github.com/meilisearch/meilisearch/archive/refs/tags/v1.60.1.tar.gz"
  sha256 "fa241ec8da9530a0e76173ef7b7f69f721d9025d82ee091422f65997a47e25ce"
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
    manifest_sha256 "87817082d6928e6bf0dc04e88fb1d1bdede24e5ee62f24725f13f48ace85eb31"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d5eacbef4a9c716d3b55ed265797947f867875e380a203a834d32c4109cec7aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1804504e45c7b4c5361e526bc9ebbbe1377cce13defee3a96e2d36fcc33524f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f0b412bff00ecd30d4dcf36416d596dda9933a2bb5ed4f6f9a34e988ea93380"
    sha256 cellar: :any,                 arm64_linux:       "12b8705e5e0cc20419012f70b69dc8b485e9a6937146a7fd7784adf994b450ac"
    sha256 cellar: :any,                 x86_64_linux:      "43646e360ca18cb509a1bd340a295ce5ed51cecd75bf82a631e25f487fa368cd"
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
