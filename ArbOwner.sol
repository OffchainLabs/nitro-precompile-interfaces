// Copyright 2021-2024, Offchain Labs, Inc.
// For license information, see https://github.com/OffchainLabs/nitro-contracts/blob/main/LICENSE
// SPDX-License-Identifier: BUSL-1.1

pragma solidity >=0.4.21 <0.9.0;

import {ArbMultiGasConstraintsTypes} from "./ArbMultiGasConstraintsTypes.sol";

/**
 * @title Provides owners with tools for managing the rollup.
 * @notice Calls by non-owners will always revert.
 * Most of Arbitrum Classic's owner methods have been removed since they no longer make sense in Nitro:
 * - What were once chain parameters are now parts of ArbOS's state, and those that remain are set at genesis.
 * - ArbOS upgrades happen with the rest of the system rather than being independent
 * - Exemptions to address aliasing are no longer offered. Exemptions were intended to support backward compatibility for contracts deployed before aliasing was introduced, but no exemptions were ever requested.
 * Precompiled contract that exists in every Arbitrum chain at 0x0000000000000000000000000000000000000070.
 *
 */
interface ArbOwner {
    /// @notice Emitted when an address is added as a transaction filterer.
    event TransactionFiltererAdded(address indexed filterer);

    /// @notice Emitted when an address is removed as a transaction filterer.
    event TransactionFiltererRemoved(address indexed filterer);

    /// @notice Emitted when the filtered funds recipient address is changed.
    /// @notice Available in ArbOS version 60 and above
    event FilteredFundsRecipientSet(address indexed newRecipient);

    /// @notice Emitted when an address is added as a chain owner.
    /// @notice Available in ArbOS version 60 and above
    event ChainOwnerAdded(address indexed owner);

    /// @notice Emitted when an address is removed as a chain owner.
    /// @notice Available in ArbOS version 60 and above
    event ChainOwnerRemoved(address indexed owner);

    /// @notice Emitted when an address is added as a native token owner.
    /// @notice Available in ArbOS version 60 and above
    event NativeTokenOwnerAdded(address indexed owner);

    /// @notice Emitted when an address is removed as a native token owner.
    /// @notice Available in ArbOS version 60 and above
    event NativeTokenOwnerRemoved(address indexed owner);

    /// @notice Add account as a chain owner
    function addChainOwner(
        address newOwner
    ) external;

    /// @notice Remove account from the list of chain owners
    function removeChainOwner(
        address ownerToRemove
    ) external;

    /// @notice See if the user is a chain owner
    function isChainOwner(
        address addr
    ) external view returns (bool);

    /// @notice Retrieves the list of chain owners
    function getAllChainOwners() external view returns (address[] memory);

    /// @notice Sets the NativeTokenManagementFrom time
    /// @notice Available in ArbOS version 41 and above
    function setNativeTokenManagementFrom(
        uint64 timestamp
    ) external;

    /// @notice Sets the TransactionFilteringFrom time
    /// @notice Available in ArbOS version 60 and above
    function setTransactionFilteringFrom(
        uint64 timestamp
    ) external;

    /// @notice Add account as a native token owner
    /// @notice Available in ArbOS version 41 and above
    function addNativeTokenOwner(
        address newOwner
    ) external;

    /// @notice Remove account from the list of native token owners
    /// @notice Available in ArbOS version 41 and above
    function removeNativeTokenOwner(
        address ownerToRemove
    ) external;

    /// @notice See if the user is a native token owner
    /// @notice Available in ArbOS version 41 and above
    function isNativeTokenOwner(
        address addr
    ) external view returns (bool);

    /// @notice Retrieves the list of native token owners
    /// @notice Available in ArbOS version 41 and above
    function getAllNativeTokenOwners() external view returns (address[] memory);

    /// @notice Add account as a transaction filterer (authorized to use ArbFilteredTransactionsManager)
    /// @notice Available in ArbOS version 60 and above
    /// @notice In ArbOS 70 and above, a filtered funds recipient must be set before adding a filterer.
    function addTransactionFilterer(
        address filterer
    ) external;

    /// @notice Remove account from the list of transaction filterers
    /// @notice Available in ArbOS version 60 and above
    function removeTransactionFilterer(
        address filterer
    ) external;

    /// @notice See if the user is a transaction filterer
    /// @notice Available in ArbOS version 60 and above
    function isTransactionFilterer(
        address filterer
    ) external view returns (bool);

    /// @notice Retrieves the list of transaction filterers
    /// @notice Available in ArbOS version 60 and above
    function getAllTransactionFilterers() external view returns (address[] memory);

    /// @notice Set the address that receives funds redirected from filtered transactions.
    /// @notice Below ArbOS 70, set to address(0) to use the networkFeeAccount as fallback.
    /// @notice Available in ArbOS version 60 and above
    function setFilteredFundsRecipient(
        address newRecipient
    ) external;

    /// @notice Get the address that receives funds redirected from filtered transactions.
    /// @notice Returns address(0) if not explicitly set (networkFeeAccount is used as fallback at runtime).
    /// @notice Available in ArbOS version 60 and above
    function getFilteredFundsRecipient() external view returns (address);

    /// @notice Set how slowly ArbOS updates its estimate of the L1 basefee
    function setL1BaseFeeEstimateInertia(
        uint64 inertia
    ) external;

    /// @notice Set the L2 basefee directly, bypassing the pool calculus
    function setL2BaseFee(
        uint256 priceInWei
    ) external;

    /// @notice Set the minimum basefee needed for a transaction to succeed
    function setMinimumL2BaseFee(
        uint256 priceInWei
    ) external;

    /// @notice Set the computational speed limit for the chain
    /// @notice Starting from ArbOS version 50, continues to set the legacy single-constraint speed limit value.
    /// @notice It does not modify the multi-constraint pricing model configuration. To configure multiple constraints, use `setGasPricingConstraints`.
    /// @notice Deprecated in ArbOS version 70 and above, where gas is always priced by the constraints and the speed limit has no effect on the L2 basefee.
    function setSpeedLimit(
        uint64 limit
    ) external;

    /// @notice Set the maximum size a tx can be
    function setMaxTxGasLimit(
        uint64 limit
    ) external;

    /// @notice Set the maximum size a block can be
    /// @notice Available in ArbOS version 50 and above
    function setMaxBlockGasLimit(
        uint64 limit
    ) external;

    /// @notice Set the L2 gas pricing inertia
    /// @notice Starting from ArbOS version 50, continues to set the single-constraint pricing inertia value.
    /// @notice It does not modify the multi-constraint pricing model configuration. To configure multiple constraints, use `setGasPricingConstraints`.
    /// @notice Deprecated in ArbOS version 70 and above, where gas is always priced by the constraints and the inertia has no effect on the L2 basefee.
    function setL2GasPricingInertia(
        uint64 sec
    ) external;

    /// @notice Set the L2 gas backlog tolerance
    /// @notice Starting from ArbOS version 50, continues to set the single-constraint backlog tolerance value.
    /// @notice It does not modify the multi-constraint pricing model configuration. There is no tolerance for backlogged gas in the new multi-constraint pricing model.
    /// @notice Deprecated in ArbOS version 70 and above, where gas is always priced by the constraints and the backlog tolerance has no effect on the L2 basefee.
    function setL2GasBacklogTolerance(
        uint64 sec
    ) external;

    /// @notice Get the network fee collector
    function getNetworkFeeAccount() external view returns (address);

    /// @notice Get the infrastructure fee collector
    /// @notice Available in ArbOS version 5 and above
    function getInfraFeeAccount() external view returns (address);

    /// @notice Set the network fee collector
    function setNetworkFeeAccount(
        address newNetworkFeeAccount
    ) external;

    /// @notice Set the infrastructure fee collector
    /// @notice Available in ArbOS version 5 and above
    function setInfraFeeAccount(
        address newInfraFeeAccount
    ) external;

    /// @notice Upgrades ArbOS to the requested version at the requested timestamp
    function scheduleArbOSUpgrade(uint64 newVersion, uint64 timestamp) external;

    /// @notice Sets equilibration units parameter for L1 price adjustment algorithm
    function setL1PricingEquilibrationUnits(
        uint256 equilibrationUnits
    ) external;

    /// @notice Sets inertia parameter for L1 price adjustment algorithm
    function setL1PricingInertia(
        uint64 inertia
    ) external;

    /// @notice Sets reward recipient address for L1 price adjustment algorithm
    function setL1PricingRewardRecipient(
        address recipient
    ) external;

    /// @notice Sets reward amount for L1 price adjustment algorithm, in wei per unit
    function setL1PricingRewardRate(
        uint64 weiPerUnit
    ) external;

    /// @notice Set how much ArbOS charges per L1 gas spent on transaction data.
    function setL1PricePerUnit(
        uint256 pricePerUnit
    ) external;

    /// @notice Set how much L1 charges per non-zero byte of calldata
    /// @notice Available in ArbOS version 50 and above
    function setParentGasFloorPerToken(
        uint64 floorPerToken
    ) external;

    /// @notice Sets the base charge (in L1 gas) attributed to each data batch in the calldata pricer
    function setPerBatchGasCharge(
        int64 cost
    ) external;

    /// @notice Sets the Brotli compression level used for fast compression
    /// @notice Available in ArbOS version 20 and above
    /// @notice In ArbOS 70 and above, a level of 255 disables compression.
    function setBrotliCompressionLevel(
        uint64 level
    ) external;

    /// @notice Sets the cost amortization cap in basis points
    function setAmortizedCostCapBips(
        uint64 cap
    ) external;

    /// @notice Releases surplus funds from L1PricerFundsPoolAddress for use
    /// @notice Available in ArbOS version 10 and above
    function releaseL1PricerSurplusFunds(
        uint256 maxWeiToRelease
    ) external returns (uint256);

    /// @notice Sets the amount of ink 1 gas buys
    /// @notice Available in ArbOS version 30 and above
    /// @param price the conversion rate (must fit in a uint24)
    function setInkPrice(
        uint32 price
    ) external;

    /// @notice Sets the maximum depth (in wasm words) a wasm stack may grow
    /// @notice Available in ArbOS version 30 and above
    function setWasmMaxStackDepth(
        uint32 depth
    ) external;

    /// @notice Sets the number of free wasm pages a tx gets
    /// @notice Available in ArbOS version 30 and above
    function setWasmFreePages(
        uint16 pages
    ) external;

    /// @notice Sets the base cost of each additional wasm page
    /// @notice Available in ArbOS version 30 and above
    function setWasmPageGas(
        uint16 gas
    ) external;

    /// @notice Sets the maximum number of pages a wasm may allocate
    /// @notice Available in ArbOS version 30 and above
    function setWasmPageLimit(
        uint16 limit
    ) external;

    /// @notice Sets the maximum size of the uncompressed wasm code in bytes
    /// @notice Available in ArbOS version 30 and above
    function setWasmMaxSize(
        uint32 size
    ) external;

    /// @notice Sets the minimum costs to invoke a program
    /// @notice Available in ArbOS version 30 and above
    /// @param gas amount of gas paid in increments of 256 when not the program is not cached
    /// @param cached amount of gas paid in increments of 64 when the program is cached
    function setWasmMinInitGas(uint8 gas, uint16 cached) external;

    /// @notice Sets the linear adjustment made to program init costs.
    /// @notice Available in ArbOS version 30 and above
    /// @param percent the adjustment (100% = no adjustment).
    function setWasmInitCostScalar(
        uint64 percent
    ) external;

    /// @notice Sets the number of days after which programs deactivate
    /// @notice Available in ArbOS version 30 and above
    function setWasmExpiryDays(
        uint16 _days
    ) external;

    /// @notice Sets the age a program must be to perform a keepalive
    /// @notice Available in ArbOS version 30 and above
    function setWasmKeepaliveDays(
        uint16 _days
    ) external;

    /// @notice Sets the number of extra programs ArbOS caches during a given block
    /// @notice Available in ArbOS version 30 and above
    function setWasmBlockCacheSize(
        uint16 count
    ) external;

    /// @notice Adds account as a wasm cache manager
    /// @notice Available in ArbOS version 30 and above
    function addWasmCacheManager(
        address manager
    ) external;

    /// @notice Removes account from the list of wasm cache managers
    /// @notice Available in ArbOS version 30 and above
    function removeWasmCacheManager(
        address manager
    ) external;

    /// @notice Sets serialized chain config in ArbOS state
    /// @notice Available in ArbOS version 11 and above
    function setChainConfig(
        string calldata chainConfig
    ) external;

    /// @notice Sets the increased calldata price feature on or off
    /// @notice The calldata floor is the EIP-7623 one before ArbOS version 70 and the EIP-7976 one from ArbOS version 70
    /// @notice Available in ArbOS version 40 and above with default as false
    function setCalldataPriceIncrease(
        bool enable
    ) external;

    /// @notice Sets the EIP-2780 intrinsic gas, EIP-8037 state gas and EIP-8038 state access pricing on or off
    /// @notice Available in ArbOS version 70 and above with default as false
    function setStateGasPricing(
        bool enable
    ) external;

    /// @notice Sets the EIP-8037 cost per state byte
    /// @notice Reverts if the cost is zero or does not fit in 32 bits
    /// @notice Available in ArbOS version 70 and above with default as 1530
    function setCostPerStateByte(
        uint64 cost
    ) external;

    /// @notice Set the backlogged amount of gas burnt used by the single-constraint pricing model only.
    /// @notice To configure backlogs for the multi-constraint pricing model, use `setGasPricingConstraints()`.
    /// @notice Deprecated in ArbOS version 70 and above, where gas is always priced by the constraints and this backlog has no effect on the L2 basefee.
    /// @param backlog The backlog value in gas units to assign to the single-constraint pricing model.
    function setGasBacklog(
        uint64 backlog
    ) external;

    /// @notice Sets the list of gas pricing constraints for the multi-constraint pricing model.
    /// @notice Replaces the existing constraints configuration and sets each constraint's starting backlog value.
    /// @notice All existing backlogs are replaced by the provided values.
    /// @notice Any changes to gas targets, inertia, or starting backlogs may cause immediate price fluctuations.
    /// @notice Operators are fully responsible for the resulting behavior and should adjust parameters carefully.
    /// @notice Use `ArbGasInfo.getGasPricingConstraints()` to retrieve the current configuration.
    /// @notice Model selection:
    /// @notice - If one or more constraints are provided, the chain switches to the multi-constraint pricing model
    /// @notice   and uses exactly the provided parameters.
    /// @notice - If zero constraints are provided, the chain uses the single-constraint pricing model.
    /// @notice   In that case, the single-constraint backlog can be set via `setBacklog`, which you may derive from multi-constraint
    /// @notice   parameters if desired.
    /// @notice In ArbOS version 70 and above, gas is always priced by the constraints and the call reverts if zero constraints are provided.
    /// @notice Available in ArbOS version 50 and above.
    /// @param constraints Array of triples (gas_target_per_second, adjustment_window_seconds, starting_backlog_value)
    ///        - gas_target_per_second: target gas usage per second for the constraint (uint64, gas/sec)
    ///        - adjustment_window_seconds: time over which the price will rise by a factor of e if demand is 2x the target (uint64, seconds)
    ///        - starting_backlog_value: initial backlog for this constraint (uint64, gas units)
    function setGasPricingConstraints(
        uint64[3][] calldata constraints
    ) external;

    /// @notice Sets the list of multi-gas pricing constraints for the multi-dimensional multi-constraint pricing model.
    /// @notice Replaces the existing configuration and initializes each constraint’s starting backlog value.
    /// @notice Any previous multi-gas constraints are discarded.
    ///
    /// @notice This method defines both the target throughput and relative weights
    /// @notice of each resource kind participating in multi-dimensional gas pricing.
    /// @notice Each constraint may specify multiple resources with different weight multipliers.
    /// @notice The final base fee is determined by the most congested resource dimension.
    ///
    /// @notice Model selection:
    /// @notice - If one or more multi-gas constraints are provided, ArbOS switches to the multi-dimensional
    /// @notice   pricing model and uses exactly the provided parameters.
    /// @notice - If zero constraints are provided, the chain reverts to the previous pricing model
    /// @notice   (either the single-constraint or single-dimensional multi-constraint configuration).
    ///
    /// @notice Available in ArbOS version 60 and above.
    /// @param constraints  Array of `ResourceConstraint` structs, each containing:
    ///        - `resources`: list of (resource kind, weight) pairs (see the ArbMultiGasConstraintsTypes library for definitions)
    ///        - `adjustmentWindowSecs`: time window (seconds) over which the price rises by a factor of e if demand is 2x the target (uint64, seconds)
    ///        - `targetPerSec`: target gas usage per second for this constraint (uint64, gas/sec)
    ///        - `backlog`: initial backlog value for this constraint  (uint64, gas units)
    function setMultiGasPricingConstraints(
        ArbMultiGasConstraintsTypes.ResourceConstraint[] calldata constraints
    ) external;

    /// @notice Enables or disables tip collection.
    /// @notice When enabled, transaction tips are sent to the network fee account.
    /// @notice Available in ArbOS version 60 and above
    function setCollectTips(
        bool collectTips
    ) external;

    /// @notice Sets the max amount of stylus contract fragments that can be used to deploy a stylus contract
    /// @notice Available in ArbOS version 60 and above
    function setMaxStylusContractFragments(
        uint8 maxFragments
    ) external;

    /// @notice Sets the constant gas charge applied before each stylus contract activation.
    /// @notice Defaults to zero.
    /// @notice Available in ArbOS version 60 and above
    function setWasmActivationGas(
        uint64 gas
    ) external;

    /// @notice Allows account to activate new stylus programs
    /// @notice Available in ArbOS version 70 and above
    function addWasmActivator(
        address activator
    ) external;

    /// @notice Removes account from the list of stylus program activators
    /// @notice Available in ArbOS version 70 and above
    function removeWasmActivator(
        address activator
    ) external;

    /// @notice Allows account to deactivate stylus programs
    /// @notice Available in ArbOS version 70 and above
    function addWasmDeactivator(
        address deactivator
    ) external;

    /// @notice Removes account from the list of stylus program deactivators
    /// @notice Available in ArbOS version 70 and above
    function removeWasmDeactivator(
        address deactivator
    ) external;

    /// @notice Switches the L1 pricer from charging per unit of compressed size to charging per raw byte
    /// @notice The compression ratio is the chain's recent raw bytes per byte compressed at its configured Brotli compression level, in basis points (10000 if compression is disabled)
    /// @notice Converts the pricer's price per unit, units since update, equilibration units and reward rate to raw byte units and sets the amortized cost cap to zero
    /// @notice Reverts if already active, if the ratio is outside 5000 to 1000000, or if the backlog target, backlog window or max price growth are unset
    /// @notice Available in ArbOS version 70 and above
    function activateRawBytePricing(
        uint64 compressionRatioBips
    ) external;

    /// @notice Sets the minimum the raw byte price moves toward, in wei per raw byte
    /// @notice Raising it above the current price does not take effect at once: the price rises toward it
    /// @notice by at most the max price growth per block
    /// @notice Available in ArbOS version 70 and above
    function setRawByteMinPrice(
        uint256 weiPerByte
    ) external;

    /// @notice Sets the minimum the raw byte price moves toward relative to the L2 base fee, in L2 gas per raw byte
    /// @notice Raising it above the current price does not take effect at once: the price rises toward it
    /// @notice by at most the max price growth per block
    /// @notice Available in ArbOS version 70 and above with default as 34
    function setRawByteMinGasPerByte(
        uint64 gasPerByte
    ) external;

    /// @notice Sets the largest factor the raw byte price can grow by from one block to the next, in basis points
    /// @notice The limit holds even when it keeps the price below its target, including the minimums set by
    /// @notice setRawByteMinPrice and setRawByteMinGasPerByte
    /// @notice Reverts if below 10000
    /// @notice Available in ArbOS version 70 and above with default as 10466
    function setRawByteMaxPriceGrowthBips(
        uint64 growthBips
    ) external;

    /// @notice Sets the target throughput, in raw bytes per second
    /// @notice The congestion backlog grows while data arrives faster than this and drains otherwise
    /// @notice Reverts if zero
    /// @notice Available in ArbOS version 70 and above with default as 285000
    function setRawByteBacklogTarget(
        uint64 bytesPerSecond
    ) external;

    /// @notice Sets the adjustment window of the raw byte congestion multiplier
    /// @notice Reverts if zero
    /// @notice Available in ArbOS version 70 and above with default as 1828
    function setRawByteBacklogWindow(
        uint64 milliseconds
    ) external;

    /// @notice Sets the account that receives what each transaction pays for L1 data above the base price,
    /// @notice once the fee reserve has reached its cap
    /// @notice The zero address sends it to the network fee account
    /// @notice Available in ArbOS version 70 and above
    function setRawByteExcessFeeRecipient(
        address recipient
    ) external;

    /// @notice Sets the base price cap multiplier, in basis points, where 10000 is 1.0
    /// @notice Each batch posting report caps the base price at this multiplier times the batch's cost,
    /// @notice divided by the bytes of space the batch took on the parent chain, including while the L1 pricer is in deficit
    /// @notice Reverts if below 10000
    /// @notice Available in ArbOS version 70 and above with default as 100000
    function setRawByteBasePriceCapMultiplierBips(
        uint64 multiplierBips
    ) external;

    /// @notice Sets the cap on the raw byte fee reserve, in wei
    /// @notice The reserve takes what each transaction pays for L1 data above the base price until it reaches the cap,
    /// @notice and covers the L1 pricer's deficits. Only what does not fit goes to the excess fee recipient
    /// @notice Lowering the cap below the reserve releases nothing: the reserve takes no more fees
    /// @notice until covering deficits brings it below the cap
    /// @notice Available in ArbOS version 70 and above with default as 0
    function setRawByteFeeReserveCap(
        uint256 weiCap
    ) external;

    /// Emitted when a successful call is made to this precompile
    event OwnerActs(bytes4 indexed method, address indexed owner, bytes data);
}
