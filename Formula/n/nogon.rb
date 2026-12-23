class Nogon < Formula
  desc "Self-hosted search engine for your browsing history"
  homepage "https://nogon.eu/"
  url "https://github.com/asciimoo/nogon/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "caabb15349dc06a6c9e4ddc8cd0a5605851ea4eacb15835797a0c57be17eaf5c"
  license "AGPL-3.0-or-later"
  head "https://github.com/asciimoo/nogon.git", branch: "master"

  bottle do
    manifest_sha256 "68100c27eb6fc87a63996de2722e3f6d93d642cb5b04402b513f41024e75810f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f733025cdf7a605fde1c67a6c6c63258d253593bc91a64d206866839f3fbc9db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "318bb6053cb33b9469a8bbd83e9acbe82971c22d12f0a261c7e1d565bfb5a026"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "19d0b059802e083e66600f5b3b3d44f16d9f38ce6764addcfbd0c57f00ebcad0"
    sha256 cellar: :any,                 arm64_linux:       "d9de4e0d2075f2b28fe164b4e5f89329a4a6863a847b3a65556e931236a68b1f"
    sha256 cellar: :any,                 x86_64_linux:      "3cda338b6b27c0f157538ebdf7eb1484878faec70858aca942cfca07144fba2c"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
    system "npm", "ci", "--workspaces", "--include=optional"
  end

  def install
    system "npm", "--offline", "run", "build", "--workspace=@nogon/app"
    (buildpath/"server/static/app").install Dir["webui/app/build/*"]

    ENV["CGO_ENABLED"] = "1" if OS.linux?
    ENV["GOPROXY"] = "off"
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"nogon", "completion")
  end

  def caveats
    <<~CAVEATS
      The hister command has been renamed to nogon. Update scripts that call hister.
      If you ran Hister as a Homebrew service, run `brew services restart nogon` after upgrading.
    CAVEATS
  end

  service do
    # Keep the existing service identity and data directory on upgrade.
    name macos: "sh.brew.hister", linux: "sh.brew.hister"
    run [opt_bin/"nogon", "listen"]
    keep_alive true
    environment_variables HISTER_DATA_DIR: var/"hister"
    log_path var/"log/hister.log"
    error_log_path var/"log/hister.log"
    working_dir var/"hister"
  end

  test do
    require "yaml"

    ENV["HISTER_DATA_DIR"] = testpath/"data"
    assert_match version.to_s, shell_output("#{bin}/nogon --version")

    config = testpath/"nogon.yml"
    system bin/"nogon", "config", "create", "--full", config
    assert_match "app:", config.read

    documents = testpath/"documents"
    documents.mkpath
    (documents/"note.md").write "Homebrew test document"
    (documents/"ignored.txt").write "Excluded by the file type filter"

    config_data = YAML.safe_load(config.read)
    config_data["indexer"]["directories"] = [{ "path" => documents.to_s, "filetypes" => ["md"] }]
    config.atomic_write config_data.to_yaml

    assert_equal "note.md\n", shell_output("#{bin}/nogon --config #{config} list-files --relative")
  end
end
