class Redress < Formula
  desc "Tool for analyzing stripped Go binaries compiled with the Go compiler"
  homepage "https://github.com/goretk/redress"
  url "https://github.com/goretk/redress/archive/refs/tags/v1.2.105.tar.gz"
  sha256 "0efc2278415a65ff991cf26374db70c8338f44ea22ef59bd86c1942bbbc5c2ba"
  license "AGPL-3.0-only"
  head "https://github.com/goretk/redress.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "000edc5a91e7ff11ac45b6061c438b7563047d1eff057385c86650f8e2e979ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a48342f53cc243a8c93ed6ac51a9a0c2f0f84910c7b7c86fa8d8fe0bd7c0d2fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1013d706204edbc30c70af5cf9ff52927824c95d51054337fa56934975d1f88a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b13dce1e791b0995ffe7762ac0c03c2d936373aca5de0050c9242d151ba96d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "05da3fb85934474945ae57b3fbd979015068ea06dc448bd39dfb5e6c5aa4ed6e"
    sha256 cellar: :any,                 x86_64_linux:      "2e02562c4de715bd2eed748d0167e8382964007f36ae0345f3fa187d78768e3a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # https://github.com/goretk/redress/blob/develop/Makefile#L11-L14
    gore_version = File.read(buildpath/"go.mod").scan(%r{goretk/gore v(\S+)}).flatten.first

    ldflags = %W[
      -X main.redressVersion=#{version}
      -X main.goreVersion=#{gore_version}
      -X main.compilerVersion=#{Formula["go"].version}
    ]

    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"redress", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Version:  #{version}", shell_output("#{bin}/redress version")

    test_bin_path = bin/"redress"
    output = shell_output("#{bin}/redress info '#{test_bin_path}'")
    assert_match "Build ID", output
  end
end
