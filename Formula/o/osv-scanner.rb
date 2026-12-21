class OsvScanner < Formula
  desc "Vulnerability scanner which uses the OSV database"
  homepage "https://google.github.io/osv-scanner/"
  url "https://github.com/google/osv-scanner/archive/refs/tags/v2.8.0.tar.gz"
  sha256 "24f5d55b3ae6b0deb77591112a10d9646d337cbeeb3226c655ca75b5cc62a25d"
  license "Apache-2.0"
  revision 1
  head "https://github.com/google/osv-scanner.git", branch: "main"

  bottle do
    manifest_sha256 "c689212ee75b9a0a35d6972c44779b2adba285ccf07caeec88c301dc4f30b392"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21273d70fae7fb45f24453fc7e3536b41ca6fd46d6b055e001e7ae851168f9b3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "24c75c0ddeebe4fc040fc01029158be143b18e96e8c177ef49a99539021a5413"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a186cd6c008a872fead00a6cb06be8088999444e9115ab8a78ee27879148d836"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fa95cdf95a04e0037cec64d6851331bea7c89a3e92b9bab7d684abbee2a6efd3"
    sha256 cellar: :any,                 x86_64_linux:      "a22efa84c9a13b1d65215e8cf615197767338b960f9e86ad8dcb11579fa4c353"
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
