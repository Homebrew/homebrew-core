class Kubetail < Formula
  desc "Logging tool for Kubernetes with a real-time web dashboard"
  homepage "https://www.kubetail.com/"
  url "https://github.com/kubetail-org/kubetail/archive/refs/tags/cli/v0.18.3.tar.gz"
  sha256 "5381adffd8f92b51144885ac738b72f552fbf209f81450a05212213be6526f1d"
  license "Apache-2.0"
  head "https://github.com/kubetail-org/kubetail.git", branch: "main"

  livecheck do
    url :stable
    regex(%r{^cli/v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "c6f57b1fe6ecb75c2f04dc04a203fd8de39cd6bd50f54ace03d5e86f3aa98d11"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "25187ff81db2da1d545feab444664489d3e98072b32bf191c439a8be9f42f3ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c93fd5df629623d06d5e3e44e96255c3ca71fa273eaa0aefe36f9ccdf4ff29ba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "68ae75dd11eb7ee2a05e78ba058194c1988968f6d72a3749220812db5b38a186"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "accb79774284004c74b0d1e011a3620c14275a25fc97a2e242968f511c30252c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6c31464b278c966713fb4fd8a4445c91dbd422153dfe8f6fe7e3cdc10f494ebd"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  deny_network_access!

  def fetch
    system "pnpm", "with", "current", "--dir", "apps/web", "fetch", "--ignore-scripts"
    cd "cli" do
      system "go", "mod", "download"
    end
  end

  def install
    inreplace "Makefile" do |s|
      s.gsub! "pnpm install --frozen-lockfile",
              "pnpm --offline with current install --frozen-lockfile"
      s.gsub! "pnpm build",
              "pnpm with current build"
    end
    system "make", "build", "VERSION=#{version}"
    bin.install "bin/kubetail"
    generate_completions_from_executable(bin/"kubetail", shell_parameter_format: :cobra)
  end

  test do
    command_output = shell_output("#{bin}/kubetail serve --test")
    assert_match "ok", command_output

    assert_match version.to_s, shell_output("#{bin}/kubetail --version")
  end
end
