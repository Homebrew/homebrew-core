class Meilisearch < Formula
  desc "Ultra relevant, instant and typo-tolerant full-text search API"
  homepage "https://docs.meilisearch.com/"
  url "https://github.com/meilisearch/meilisearch/archive/refs/tags/v1.60.2.tar.gz"
  sha256 "ca1e1a641bc5d69f45d732c1f8ee834a1efe2ebb8417004e3aa54003c3a00cc9"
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
    manifest_sha256 "75a95630a92474cc93353f2a32c982823fd295ee733086f098ae29530aea1f37"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fb207aeb7b98ac2752eaee759bf124838803065256543e97eb85b279c41c88a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "894ce9779ea87812c06f21ba366e3f8126aa81882eafb463ea51a288e345bea5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "80968e6cd9eaa6ef1ab79eed717078b68b072030b1dbc470fcb5b64ded105f05"
    sha256 cellar: :any,                 arm64_linux:       "679e1bb3617754a5b00952dd1c387c22ea375e59625733d07f3d8d668a65cf10"
    sha256 cellar: :any,                 x86_64_linux:      "4d5d82ccb76be154006345346238b30a96550152461e53f3fdfeb8335dfebd6b"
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
