import { ethers } from "hardhat";

async function main() {
  const name = process.env.CONTRACT_NAME || "ProfileNFT";
  const symbol = process.env.CONTRACT_SYMBOL || "PNFT";
  const baseUri = process.env.BASE_URI || "https://yourapp.vercel.app/api/preview?fid=";
  const royaltyRecipient = process.env.FEE_WALLET || "0x0000000000000000000000000000000000000000";
  const royaltyBps = process.env.ROYALTY_BPS ? Number(process.env.ROYALTY_BPS) : 500; // 5%

  const Factory = await ethers.getContractFactory("ProfileNFT");
  const contract = await Factory.deploy(name, symbol, baseUri, royaltyRecipient, royaltyBps);
  await contract.deployed();
  console.log("ProfileNFT deployed to:", contract.address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
