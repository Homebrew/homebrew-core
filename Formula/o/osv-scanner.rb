class OsvScanner < Formula
  desc "Vulnerability scanner which uses the OSV database"
  homepage "https://google.github.io/osv-scanner/"
  url "https://github.com/google/osv-scanner/archive/refs/tags/v2.8.1.tar.gz"
  sha256 "eba6c3a264d1ef8e663cce858ce38374738f25b96251a0bcf93b1bfafc0c389d"
  license "Apache-2.0"
  head "https://github.com/google/osv-scanner.git", branch: "main"

  bottle do
    manifest_sha256 "5e3dc105a50a5b3c673d81afbd53e8368e2f2c887603343a3a00cebbbc26b546"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b6ac10a29f3ba2d265c03453aeab16b7a924debc039d939c32adc0cf8846d55e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b6ac10a29f3ba2d265c03453aeab16b7a924debc039d939c32adc0cf8846d55e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6ac10a29f3ba2d265c03453aeab16b7a924debc039d939c32adc0cf8846d55e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c518f432936200115faf33cac327a1075377f3f9e6a8db7fb90607e0cf11ebfd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5cbe6261e0b65a7cd5829613c7a649ec3e632146665b4a58403068eae7b7bacc"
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
