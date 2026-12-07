class Meilisearch < Formula
  desc "Ultra relevant, instant and typo-tolerant full-text search API"
  homepage "https://docs.meilisearch.com/"
  url "https://github.com/meilisearch/meilisearch/archive/refs/tags/v1.60.0.tar.gz"
  sha256 "52b76a01559f6fb518c6c7f8b37699e2958559cb8fbfd029c7dfb4f8d10e13b7"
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
    manifest_sha256 "8fcde874f6141a2405146964bef39b335f78a48abfe87bea3c045bbfaa3bae5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b6dfeb925548ea60792836415d6314416a67adefff3bb941f9538dc174211a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd43de17583cddce23414f2dfd86f5cf3e40ed955a0232038b7cf0ecf6eefb1c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6887bf55bb391f82e83ab6a6ce28bc4a41d15244863ad898c0b4cbb91bc3beb"
    sha256 cellar: :any,                 arm64_linux:       "3edadaebcaed44a07dfa8ca24c169995a0bf435bc2eedc75396b0c8ccb664bb3"
    sha256 cellar: :any,                 x86_64_linux:      "8adcb913a4201780ec380504cd993d9c09525a56eb808590b0df89cb10c021c4"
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
