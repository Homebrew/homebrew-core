class Openbao < Formula
  desc "Provides a software solution to manage, store, and distribute sensitive data"
  homepage "https://openbao.org/"
  url "https://github.com/openbao/openbao.git",
      tag:      "v2.7.4",
      revision: "d4c90227aed1b223f313500d5aaccef7c39fdc3f"
  license "MPL-2.0"
  head "https://github.com/openbao/openbao.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ff6952a8f785291ee7b888b3aa251b01607d9d6754f02ae49b3d53e5bf916eee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "991a4e02e704442095a7e8af96495b72fbf4d890cd4c665e9e6d302adc35eba0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dee4c0238f79969489bc2c7de8ae56eb4bceead95298f8acac9d4572ddbd2fc5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61dd829f7f39c9f1308c25f0c3c387e3cd3b75374b6db61dc6c739d25a2b2c7e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "209bb4d44a4031168d0599f23c1f7605ce62258c08dcaa3963378cb122fc7551"
    sha256 cellar: :any,                 x86_64_linux:      "f508099a5c25edaf3c94ae312e76fbbbcb8c2986757ffc13add2b3a452b67899"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm@10" => :build

  conflicts_with "bao", because: "both install `bao` binaries"

  # `test do` block runs a local server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    cd "ui" do
      # Prevent pnpm from downloading another copy due to `packageManager` field
      # TODO: pnpm 11+ needs pmOnFail rather than managePackageManagerVersions or `pnpm with current`
      (buildpath/"ui/pnpm-workspace.yaml").append_lines "managePackageManagerVersions: false"
      system "pnpm", "install", "--frozen-lockfile"
    end
  end

  def install
    # Build ui assets
    # FIXME: Poyfill to restore `util.isRegExp` for node 23+: https://github.com/openbao/openbao/issues/731
    polyfill = <<~JS.chomp.gsub("\n", "; ")
      import u from 'util'
      u.isRegExp ??= v => Object.prototype.toString.call(v) === '[object RegExp]'
    JS
    ENV["NODE_OPTIONS"] = "--import \"data:text/javascript,#{polyfill}\""

    cd "ui" do
      system "pnpm", "--offline", "build"
    end

    ldflags = %W[
      -X github.com/openbao/openbao/v2/internal/version.fullVersion=#{version}
      -X github.com/openbao/openbao/v2/internal/version.GitCommit=#{Utils.git_head}
      -X github.com/openbao/openbao/v2/internal/version.CommitDate=#{time.iso8601}
    ]
    tags = %w[testonly ui]
    system "go", "build", *std_go_args(ldflags:, tags:, output: bin/"bao")
  end

  service do
    run [opt_bin/"bao", "server", "-dev"]
    keep_alive true
    working_dir var
    log_path var/"log/openbao.log"
    error_log_path var/"log/openbao.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bao version")

    addr = "127.0.0.1:#{free_port}"
    ENV["VAULT_DEV_LISTEN_ADDRESS"] = addr
    ENV["VAULT_ADDR"] = "http://#{addr}"

    with_test_process(bin/"bao", "server", "-dev") do
      sleep 5
      system bin/"bao", "status"

      # Check the ui was properly embedded
      assert_match "User-agent", shell_output("curl #{addr}/robots.txt")
    end
  end
end
