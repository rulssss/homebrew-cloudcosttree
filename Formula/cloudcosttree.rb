class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.41/cloudcosttree-darwin-arm64"
      sha256 "ec2d6180421f9d6ea5de1fbdb500f2a6ea832e10481e97fad39f4b50e7771e76"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.41/cloudcosttree-darwin-amd64"
      sha256 "2e8e72ba1c8c0a1bad2c4e4c3c2378e70da4f4b777ac32380027c47e9d619f35"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.41/cloudcosttree-linux-arm64"
      sha256 "89e89981501a9f89e472a9c081d9483d636a30da2764a9eacaab94a8bb90bc6d"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.41/cloudcosttree-linux-amd64"
      sha256 "9d4460ab5ad2546b8c5d77e9c2ddd1df36dd3dfb1a53abd14cdcce07c71228bf"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.41/prices.json"
    sha256 "47a6729912db17fd0d4129fcb98023379244b33597ac957b3244b03bd11fb51e"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
