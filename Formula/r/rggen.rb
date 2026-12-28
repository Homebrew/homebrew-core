class Rggen < Formula
  desc "Code generation tool for control and status registers"
  homepage "https://rggen.github.io/rggen-webui/"
  license "MIT"
  revision 1

  stable do
    # Using gem as repo does not have Gemfile.lock and needs git checkout due to `git ls-files`
    url "https://rubygems.org/downloads/rggen-0.36.1.gem"
    sha256 "ce115711f2f5849a446607bb38d0e9d6819679f8b2eec329b4cb067cd50c37c7"

    # List with `gem install --cooldown 1 --platform ruby --explain rggen:#{version} rggen-verilog rggen-veryl rggen-vhdl`
    resource "rggen-verilog" do
      url "https://rubygems.org/downloads/rggen-verilog-0.14.0.gem"
      sha256 "d89f715d899b996315fb3d9adce1b643b5ba3e70e3918486f40eb311180fad85"
    end

    resource "rggen-veryl" do
      url "https://rubygems.org/downloads/rggen-veryl-0.8.0.gem"
      sha256 "bd2eb25c42e78b8ce1860e8dc573e9e59be21cb60952d27104ac63ad978db411"
    end

    resource "rggen-vhdl" do
      url "https://rubygems.org/downloads/rggen-vhdl-0.13.0.gem"
      sha256 "e4cb16203d5e8671192eef9529902e836ae8908e377be63cc8b17621d0096344"
    end

    resource "bigdecimal" do
      url "https://rubygems.org/downloads/bigdecimal-4.0.1.gem"
      sha256 "8b07d3d065a9f921c80ceaea7c9d4ae596697295b584c296fe599dd0ad01c4a7"
    end

    resource "csv" do
      url "https://rubygems.org/downloads/csv-3.3.5.gem"
      sha256 "6e5134ac3383ef728b7f02725d9872934f523cb40b961479f69cf3afa6c8e73f"
    end

    resource "docile" do
      url "https://rubygems.org/downloads/docile-1.4.1.gem"
      sha256 "96159be799bfa73cdb721b840e9802126e4e03dfc26863db73647204c727f21e"
    end

    resource "erubi" do
      url "https://rubygems.org/downloads/erubi-1.13.1.gem"
      sha256 "a082103b0885dbc5ecf1172fede897f9ebdb745a4b97a5e8dc63953db1ee4ad9"
    end

    resource "facets" do
      url "https://rubygems.org/downloads/facets-4.3.0.gem"
      sha256 "5960781923b171a2bd0646db15587fd6ac5ad13afebca3d71f141021c2bf1692"
    end

    resource "mini_portile2" do
      url "https://rubygems.org/downloads/mini_portile2-2.8.9.gem"
      sha256 "0cd7c7f824e010c072e33f68bc02d85a00aeb6fce05bb4819c03dfd3c140c289"
    end

    resource "nokogiri" do
      url "https://rubygems.org/downloads/nokogiri-1.19.7.gem"
      sha256 "abe94507c54cb18f872777b16bdca4aad32b1abdc4c52fe843f1c80fbdf992b8"
    end

    resource "racc" do
      url "https://rubygems.org/downloads/racc-1.8.1.gem"
      sha256 "4a7f6929691dbec8b5209a0b373bc2614882b55fc5d2e447a21aaa691303d62f"
    end

    resource "rexml" do
      url "https://rubygems.org/downloads/rexml-3.4.4.gem"
      sha256 "19e0a2c3425dfbf2d4fc1189747bdb2f849b6c5e74180401b15734bc97b5d142"
    end

    resource "rggen-c-header" do
      url "https://rubygems.org/downloads/rggen-c-header-0.7.0.gem"
      sha256 "7823746ddbc4e801ffc480c5169e82b46e99437a2311e2590330687a11516e9c"
    end

    resource "rggen-core" do
      url "https://rubygems.org/downloads/rggen-core-0.36.1.gem"
      sha256 "0d89ff0dcd5419158557357a8baedbf19b99df6ef75668374002a428da7e4928"
    end

    resource "rggen-default-register-map" do
      url "https://rubygems.org/downloads/rggen-default-register-map-0.36.1.gem"
      sha256 "3c81e3edd08c5c1529270491b4ca4cbf347fe7e46be5638def2c217f5cbe6627"
    end

    resource "rggen-markdown" do
      url "https://rubygems.org/downloads/rggen-markdown-0.28.0.gem"
      sha256 "5521a9f309c835c3d19cc5440f704c8cf740e11ffe84ff5ab9e4097252b2cc0e"
    end

    resource "rggen-spreadsheet-loader" do
      url "https://rubygems.org/downloads/rggen-spreadsheet-loader-0.27.0.gem"
      sha256 "65b5b3533560c5aedc964b67f91a5ed565007546d2a5033e9a1d18c6ec45d8d4"
    end

    resource "rggen-systemverilog" do
      url "https://rubygems.org/downloads/rggen-systemverilog-0.36.0.gem"
      sha256 "89ca199e20ffe7848720dcce1b639b0ae678a8d53cf04e5e03e14463587a2f63"
    end

    resource "rubyzip" do
      url "https://rubygems.org/downloads/rubyzip-3.9.0.gem"
      sha256 "e5087dd0f4604ae37a55b09b6f9fdc88b276e7c8fe057137591693da5639bf90"
    end

    resource "simple_xlsx_reader" do
      url "https://rubygems.org/downloads/simple_xlsx_reader-5.1.0.gem"
      sha256 "95b6e1ab6fbefcd70d1d127cc816098ff89d114f4fbf552515852c1a798eb6d9"
    end

    resource "spreadbase" do
      url "https://rubygems.org/downloads/spreadbase-0.6.1.gem"
      sha256 "09dc5e2f008fe354d77102dacab524e65eec557024f77e00d559c4b16809bf98"
    end

    resource "tomlrb" do
      url "https://rubygems.org/downloads/tomlrb-3.0.0.gem"
      sha256 "e7122820cbb9b940d1758eecb6d1d4ee97c582efa37f06e0100a97cb17a566f5"
    end

    resource "yps" do
      url "https://rubygems.org/downloads/yps-1.0.0.gem"
      sha256 "460b9f8ed142c417735e57fc472b0898fa889f91c10eea16f32906c5c84dce21"
    end
  end

  bottle do
    rebuild 1
    manifest_sha256 "64cfd89610cdfb850ffb6ac5a79f85e4645e56ed13369a7cb8b16e29cdee4b33"
    sha256 cellar: :any, arm64_golden_gate: "3f7019334c1d6e194d5145e71f6fd079f19821bbd1545aee69fa02452098227b"
    sha256 cellar: :any, arm64_tahoe:       "40c01ffbf2b1c2a3bb1ff4441bcfe93246432e8466b806909224fd426b182728"
    sha256 cellar: :any, arm64_sequoia:     "1da72cc7875b059dca71d4e3d2c92ebcc9fe7a496905b355159895cbc71d1c8c"
    sha256 cellar: :any, arm64_linux:       "7b6d29e01966ab31f6feb5b994a114485f5e442bfa5c4da8ee8b98f4c3aea164"
    sha256 cellar: :any, x86_64_linux:      "8b316bc833b2aa31d0212dc3051ff875dc5f803b55a11be8765488d79993662e"
  end

  head do
    url "https://github.com/rggen/rggen.git", branch: "master"

    resource "rggen-verilog" do
      url "https://github.com/rggen/rggen-verilog.git", branch: "master"
    end

    resource "rggen-veryl" do
      url "https://github.com/rggen/rggen-veryl.git", branch: "master"
    end

    resource "rggen-vhdl" do
      url "https://github.com/rggen/rggen-vhdl.git", branch: "master"
    end

    # Needed to run bundle commands
    resource "rggen-devtools" do
      url "https://github.com/rggen/rggen-devtools.git", branch: "master"
    end
  end

  depends_on "ruby"

  uses_from_macos "libxml2" # for nokogiri
  uses_from_macos "libxslt" # for nokogiri

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Allow HEAD build to resolve dependencies. Stable build uses resources since no Gemfile.lock
    return unless build.head?

    # Set up layout so Gemfile finds rggen-devtools
    (buildpath/"rggen").install buildpath.children
    resource("rggen-devtools").stage("rggen-devtools")

    ENV["BUNDLE_PATH"] = ".bundle"

    cd "rggen" do
      system "bundle", "cache", "--no-install"
    end
  end

  def install
    ENV["GEM_HOME"] = libexec

    if build.head?
      cd "rggen"
      system "bundle", "config", "set", "build.nokogiri", "--use-system-libraries"
      system "bundle", "install", "--local"
      %w[rggen-verilog rggen-veryl rggen-vhdl].each do |plugin|
        resource(plugin).stage do
          system "gem", "build", "#{plugin}.gemspec"
          system "gem", "install", "--ignore-dependencies", Dir["#{plugin}-*.gem"].first
        end
      end
      system "gem", "build", "#{name}.gemspec"
      gem = Dir["#{name}-*.gem"].first
    else
      resources.each do |r|
        args = ["--ignore-dependencies", "--no-document", "--install-dir", libexec]
        args += ["--", "--use-system-libraries"] if r.name == "nokogiri"
        system "gem", "install", r.cached_download, *args
      end
    end

    system "gem", "install", "--ignore-dependencies", (gem || "#{name}-#{version}.gem")

    bin.install libexec/"bin/#{name}"
    bin.env_script_all_files(libexec/"bin", GEM_HOME: ENV["GEM_HOME"])
  end

  test do
    test_file = testpath/"test.toml"
    test_file.write <<~TOML
      [[register_blocks]]
      name      = 'test'
      byte_size = 1
      bus_width = 8
      [[register_blocks.registers]]
      name = 'test_register'
      [[register_blocks.registers.bit_fields]]
      name           = 'test_rw_field'
      bit_assignment = { width = 6 }
      type           = 'rw'
      initial_value  = 0
      [[register_blocks.registers.bit_fields]]
      name           = 'test_res_fieldres'
      bit_assignment = { width = 2 }
      type           = 'reserved'
    TOML

    command = "#{bin}/rggen --plugin rggen-vhdl --plugin rggen-verilog --plugin rggen-veryl --load-only #{test_file}"
    assert_empty shell_output(command).strip
  end
end
