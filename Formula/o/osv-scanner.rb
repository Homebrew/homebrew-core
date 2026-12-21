class OsvScanner < Formula
  desc "Vulnerability scanner which uses the OSV database"
  homepage "https://google.github.io/osv-scanner/"
  url "https://github.com/google/osv-scanner/archive/refs/tags/v2.8.0.tar.gz"
  sha256 "24f5d55b3ae6b0deb77591112a10d9646d337cbeeb3226c655ca75b5cc62a25d"
  license "Apache-2.0"
  revision 1
  head "https://github.com/google/osv-scanner.git", branch: "main"

  bottle do
    manifest_sha256 "7a8052508b1f0ab7afeb5689bc2cae4d2cc188c6ecc79da4cb2961dfd1e6c486"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dae929b46415f4b9cca6c0d6ae93fcb769e5f7a1cd2820d9bfd75b0e50c7fbb9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dae929b46415f4b9cca6c0d6ae93fcb769e5f7a1cd2820d9bfd75b0e50c7fbb9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dae929b46415f4b9cca6c0d6ae93fcb769e5f7a1cd2820d9bfd75b0e50c7fbb9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "acf3fc7e4a48aa82fae79b5501d56ffb7721b47589cd0032595381c567ec2b08"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5b63a7f5c6326913aa9089c130b27a342b0641900db5f255d93312735319b8c8"
  end

  depends_on "go" => :build

  # `test do` block queries api.osv.dev
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args, "./cmd/osv-scanner"
  end

  test do
    (testpath/"go.mod").write <<~GOMOD
      module my-library

      require (
        github.com/BurntSushi/toml v1.0.0
      )
    GOMOD

    output = shell_output("#{bin}/osv-scanner scan source --no-call-analysis=go --format=json " \
                          "--all-packages --lockfile=#{testpath}/go.mod")
    packages = JSON.parse(output).fetch("results").flat_map { |result| result.fetch("packages") }
    assert_equal [{ "name" => "github.com/BurntSushi/toml", "version" => "1.0.0", "ecosystem" => "Go" }],
                 packages.map { |package| package.fetch("package").slice("name", "version", "ecosystem") }
  end
end
