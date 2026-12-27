class Zlint < Formula
  desc "X.509 Certificate Linter focused on Web PKI standards and requirements"
  homepage "https://zmap.io/"
  url "https://github.com/zmap/zlint/archive/refs/tags/v3.7.4.tar.gz"
  sha256 "5dede61fd8ee0b4a0387528587769f7353f8fd46d45a235af76719e403fcd0a9"
  license "Apache-2.0"
  head "https://github.com/zmap/zlint.git", branch: "master"

  bottle do
    manifest_sha256 "97f4742142b4e6872b8b1971dbfd0f0053720293a6b4166bab36ad8e6b2c8958"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ee3c648609f90d9a0afeb9530be6f657645b93a89885c3c8c0c60fa9b3c67866"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ee3c648609f90d9a0afeb9530be6f657645b93a89885c3c8c0c60fa9b3c67866"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ee3c648609f90d9a0afeb9530be6f657645b93a89885c3c8c0c60fa9b3c67866"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "639ad6f5f7dfaa0ffc249d306de6bda8ac2753268559784cc081103db509510d"
    sha256 cellar: :any,                 x86_64_linux:      "e42b5f5843532164d0db4332006ef958aeec75cb5e69888f78a7bd3e2ac60358"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "v3"
  end

  def install
    system "go", "build", "-C", "v3", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/zlint"
  end

  test do
    assert_match "ZLint version #{version}", shell_output("#{bin}/zlint -version")

    (testpath/"cert.pem").write <<~PEM
      -----BEGIN CERTIFICATE-----
      MIIB3jCCAWSgAwIBAgIUU3hxzxSDV5V1DeRyZjgzdPKatBEwCgYIKoZIzj0EAwMw
      HjEcMBoGA1UEAwwTaG9tZWJyZXctemxpbnQtdGVzdDAeFw0yMjAxMDEwMDAwMDBa
      Fw0yMzAxMDEwMDAwMDBaMB4xHDAaBgNVBAMME2hvbWVicmV3LXpsaW50LXRlc3Qw
      djAQBgcqhkjOPQIBBgUrgQQAIgNiAASn3DDorzrDQiWnnXv0uS722si9zx1HK6Va
      CXQpHm/8t1SmMEYdVIU4j5UzbVKpoMIkk9twC3AiDUVZwdBNL2rqO8smZiKOh0Tz
      BnRf8OBu55C7fsCHRayljjW0IpyZCjCjYzBhMB0GA1UdDgQWBBRIDxULqVXg4e4Z
      +3QzKRG4UpfiFjAfBgNVHSMEGDAWgBRIDxULqVXg4e4Z+3QzKRG4UpfiFjAPBgNV
      HRMBAf8EBTADAQH/MA4GA1UdDwEB/wQEAwIBhjAKBggqhkjOPQQDAwNoADBlAjBO
      c1zwDbnya5VkmlROFco5TpcZM7w1L4eRFdJ/q7rZF5udqVuy4vtu0dJaazwiMusC
      MQDEMciPyBdrKwnJilT2kVwIMdMmxAjcmV048Ai0CImT5iRERKdBa7QeydMcJo3Z
      7zs=
      -----END CERTIFICATE-----
    PEM

    output = shell_output("#{bin}/zlint -longSummary cert.pem")
    %w[
      e_ca_organization_name_missing
      e_ca_country_name_missing
    ].each do |err|
      assert_match err, output
    end
  end
end
