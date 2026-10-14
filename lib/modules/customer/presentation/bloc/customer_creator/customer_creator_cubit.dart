// ignore_for_file: unused_field

// Dart imports:
import 'dart:async';
import 'dart:developer';

// Flutter imports:
import 'package:app_jspecas/core/config/dependecy_injection.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/user_exists.dart';
import 'package:app_jspecas/modules/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app_jspecas/modules/seller/domain/entities/seller.dart';
import 'package:app_jspecas/modules/seller/domain/usecases/get_sellers_by_company.dart';
import 'package:app_jspecas/modules/user/domain/entities/user_preferences.dart';
import 'package:brasil_fields/brasil_fields.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:app_jspecas/core/domain/usecases/usecase.dart';
import 'package:app_jspecas/core/errors/failures.dart';
import 'package:app_jspecas/core/utils/helpers.dart';
import 'package:app_jspecas/modules/address/data/models/address_model.dart';
import 'package:app_jspecas/modules/address/data/models/city_model.dart';
import 'package:app_jspecas/modules/address/data/models/federal_unit_model.dart';
import 'package:app_jspecas/modules/address/data/models/neighborhood_model.dart';
import 'package:app_jspecas/modules/address/data/models/street_address_model.dart';
import 'package:app_jspecas/modules/address/domain/entities/address.dart';
import 'package:app_jspecas/modules/address/domain/entities/city.dart';
import 'package:app_jspecas/modules/address/domain/entities/federal_unit.dart';
import 'package:app_jspecas/modules/address/domain/entities/neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address.dart';
import 'package:app_jspecas/modules/address/domain/entities/street_address_type.dart';
import 'package:app_jspecas/modules/address/domain/usecases/create_city.dart';
import 'package:app_jspecas/modules/address/domain/usecases/create_neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/usecases/create_street_address.dart';
import 'package:app_jspecas/modules/address/domain/usecases/get_address_by_postal_code.dart';
import 'package:app_jspecas/modules/address/domain/usecases/get_federal_units.dart';
import 'package:app_jspecas/modules/address/domain/usecases/get_street_address_types.dart';
import 'package:app_jspecas/modules/address/domain/usecases/search_city.dart';
import 'package:app_jspecas/modules/address/domain/usecases/search_neighborhood.dart';
import 'package:app_jspecas/modules/address/domain/usecases/search_street_address.dart';
import 'package:app_jspecas/modules/auth/domain/entities/user.dart';
import 'package:app_jspecas/modules/auth/domain/usecases/get_user.dart';
import 'package:app_jspecas/modules/company/domain/entities/company.dart';
import 'package:app_jspecas/modules/company/domain/usecases/retrieve_company.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_address.dart';
import 'package:app_jspecas/modules/customer/domain/entities/customer_lead.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/create_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/delete_customer.dart';
import 'package:app_jspecas/modules/customer/domain/usecases/search_customer.dart';
import 'package:app_jspecas/modules/customer/presentation/bloc/customer_creator/customer_creator_state.dart';
import 'package:app_jspecas/modules/customer/presentation/widgets/customer_selector/customer_creator/modals/customer_creator_search_modal.dart';

class CustomerCreatorCubit extends Cubit<CustomerCreatorState> {
  late final SearchCustomer _searchCustomer;
  late final DeleteCustomer _deleteCustomer;
  late final CreateCustomer _createCustomer;

  late final GetAddressByPostalCode _getAddressByPostalCode;
  late final GetFederalUnits _getFederalUnits;

  late final SearchStreetAddress _searchStreetAddress;
  late final GetStreetAddressTypes _getStreetAddressTypes;
  late final SearchNeighborhood _searchNeighborhood;
  late final SearchCity _searchCity;

  late final CreateStreetAddress _createStreetAddress;
  late final CreateNeighborhood _createNeighborhood;
  late final CreateCity _createCity;

  late final GetUser _getUser;
  late final RetrieveCompany _retrieveCompany;

  late final UserExists _userExists;

  late final GetSellersByCompany _getSellersByCompany;

  late final CarouselSliderController _carouselController;
  late final GlobalKey<FormState> _documentFormKey;
  late final GlobalKey<FormState> _detailsFormKey;
  late final GlobalKey<FormState> _postalCodeFormKey;
  late final GlobalKey<FormState> _addressFormKey;
  late final GlobalKey<FormState> _complementFormKey;

  late final TextEditingController _documentController;
  late final TextEditingController _postalCodeController;

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  late final TextEditingController _sellerController;

  CustomerCreatorStage stage = CustomerCreatorStage.details;

  bool isDocumentSet = false;
  bool isPostalCodeSet = false;
  String? document;
  String? email;
  String? name;
  String? corporateName;
  String? phone;
  String? cityCode;
  bool? isPublicAgency;
  bool? isRuralProducer;
  PersonType personType = PersonType.physical;
  String? postalCode;
  String? addressNumber;
  String? addressComplement;

  Address? address;
  Address manualAddress = const Address.empty();
  bool hasFoundAddress = false;

  Customer? _foundCustomer;

  bool _iDontKnowPostalCode = false;

  Timer? _debounce;
  final List<StreetAddressType> _streetAddressTypes = [];
  final List<StreetAddressType> _filteredStreetAddresses = [];

  final List<FederalUnit> _federalUnits = [];
  final List<FederalUnit> _filteredFederalUnits = [];

  final List<StreetAddress> _streetAddresses = [];
  final List<Neighborhood> _neighborhoods = [];
  final List<City> _cities = [];

  final List<Seller> _sellers = [];
  Seller? _selectedSeller;

  // Festa do Caminhoneiro - Posto Valen
  bool _isFestaDoCaminhoneiro = false;
  String? _socialNetwork;
  String _socialNetworkType = 'Instagram';
  String? _truckBrand;

  CustomerCreatorCubit({
    required SearchCustomer searchCustomer,
    required DeleteCustomer deleteCustomer,
    required GetAddressByPostalCode getAddressByPostalCode,
    required GetFederalUnits getFederalUnits,
    required GetStreetAddressTypes getStreetAddressTypes,
    required SearchStreetAddress searchStreetAddress,
    required SearchNeighborhood searchNeighborhood,
    required SearchCity searchCity,
    required CreateStreetAddress createStreetAddress,
    required CreateNeighborhood createNeighborhood,
    required CreateCity createCity,
    required CreateCustomer createCustomer,
    required GetUser getUser,
    required RetrieveCompany retrieveCompany,
    required UserExists userExists,
    required GetSellersByCompany getSellersByCompany,
    required CarouselSliderController carouselController,
    required GlobalKey<FormState> documentFormKey,
    required GlobalKey<FormState> detailsFormKey,
    required GlobalKey<FormState> addressFormKey,
    required GlobalKey<FormState> postalCodeFormKey,
    required GlobalKey<FormState> complementFormKey,
    required TextEditingController documentController,
    required TextEditingController postalCodeController,
    required TextEditingController searchController,
    required TextEditingController nameController,
    required TextEditingController emailController,
    required TextEditingController phoneController,
    required TextEditingController sellerController,
  }) : super(CustomerCreatorInitial()) {
    _searchCustomer = searchCustomer;
    _deleteCustomer = deleteCustomer;
    _getAddressByPostalCode = getAddressByPostalCode;
    _getFederalUnits = getFederalUnits;
    _searchStreetAddress = searchStreetAddress;
    _getStreetAddressTypes = getStreetAddressTypes;
    _searchNeighborhood = searchNeighborhood;
    _searchCity = searchCity;
    _createStreetAddress = createStreetAddress;
    _createNeighborhood = createNeighborhood;
    _createCity = createCity;
    _createCustomer = createCustomer;
    _getUser = getUser;
    _retrieveCompany = retrieveCompany;
    _userExists = userExists;
    _getSellersByCompany = getSellersByCompany;
    _carouselController = carouselController;
    _documentFormKey = documentFormKey;
    _detailsFormKey = detailsFormKey;
    _addressFormKey = addressFormKey;
    _postalCodeFormKey = postalCodeFormKey;
    _complementFormKey = complementFormKey;
    _documentController = documentController;
    _postalCodeController = postalCodeController;
    _nameController = nameController;
    _emailController = emailController;
    _phoneController = phoneController;
    _sellerController = sellerController;
  }

  CarouselSliderController get carouselController => _carouselController;
  GlobalKey<FormState> get documentFormKey => _documentFormKey;
  GlobalKey<FormState> get detailsFormKey => _detailsFormKey;
  GlobalKey<FormState> get addressFormKey => _addressFormKey;
  GlobalKey<FormState> get postalCodeFormKey => _postalCodeFormKey;
  GlobalKey<FormState> get complementFormKey => _complementFormKey;
  TextEditingController get documentController => _documentController;
  TextEditingController get postalCodeController => _postalCodeController;
  TextEditingController get nameController => _nameController;
  TextEditingController get emailController => _emailController;
  TextEditingController get phoneController => _phoneController;
  TextEditingController get sellerController => _sellerController;

  List<StreetAddressType> get streetAddressTypes => _streetAddressTypes;
  List<FederalUnit> get federalUnits => _federalUnits;
  List<FederalUnit> get filteredFederalUnits => _filteredFederalUnits;
  List<StreetAddressType> get filteredStreetAddresses =>
      _filteredStreetAddresses;

  List<StreetAddress> get streetAddresses => _streetAddresses;
  List<Neighborhood> get neighborhoods => _neighborhoods;
  List<City> get cities => _cities;

  User? get user => _getUser.call(NoParams()).fold(
        (l) => null,
        (r) => r,
      );

  Company? get company =>
      _retrieveCompany.call(NoParams()).getOrElse(() => null);

  String? get initialStreetAddressTypeValue {
    if (hasFoundAddress && address != null) {
      return address!.streetAddress.type;
    }

    if (manualAddress.streetAddress.type != null &&
        manualAddress.streetAddress.type!.isNotEmpty) {
      return manualAddress.streetAddress.type;
    }

    return null;
  }

  String? get initialStreetAddressValue {
    if (hasFoundAddress && address != null) {
      return address!.streetAddress.name;
    }

    if (manualAddress.streetAddress.name.isNotEmpty) {
      return manualAddress.streetAddress.name;
    }

    return null;
  }

  String? get initialNeighborhoodValue {
    if (hasFoundAddress && address != null) {
      return address!.neighborhood.name;
    }

    if (manualAddress.neighborhood.name.isNotEmpty) {
      return manualAddress.neighborhood.name;
    }

    return null;
  }

  String? get initialCityValue {
    if (hasFoundAddress && address != null) {
      return address!.city.name;
    }

    if (manualAddress.city.name.isNotEmpty) {
      return manualAddress.city.name;
    }

    return null;
  }

  String? get initialFederalUnitValue {
    if (hasFoundAddress && address != null) {
      return address!.federalUnit.initials;
    }

    if (manualAddress.city.federalUnitId != 0) {
      return federalUnits
          .firstWhere(
            (element) => element.id == manualAddress.city.federalUnitId,
          )
          .name;
    }

    return null;
  }

  bool get hasCustomerDetail {
    // if (personType == null) {
    //   return (name != null && name!.isNotEmpty) ||
    //       (email != null && email!.isNotEmpty) ||
    //       (phone != null && phone!.isNotEmpty) ||
    //       (corporateName != null && corporateName!.isNotEmpty);
    // }

    if (personType == PersonType.physical) {
      return (name != null && name!.isNotEmpty) ||
          (email != null && email!.isNotEmpty) ||
          (phone != null && phone!.isNotEmpty) ||
          isRuralProducer != null;
    }

    return (corporateName != null && corporateName!.isNotEmpty) ||
        (email != null && email!.isNotEmpty) ||
        (phone != null && phone!.isNotEmpty) ||
        isPublicAgency != null;
  }

  bool get hasCustomerAddress {
    return manualAddress.postalCode.isNotEmpty ||
        manualAddress.streetAddress.name.isNotEmpty ||
        manualAddress.neighborhood.name.isNotEmpty ||
        manualAddress.city.name.isNotEmpty ||
        manualAddress.city.federalUnitId != 0;
  }

  bool get isManualAddressValid {
    return manualAddress.postalCode.isNotEmpty &&
        manualAddress.streetAddress.id > 0 &&
        manualAddress.neighborhood.id != 0 &&
        manualAddress.city.id != 0;
  }

  Customer? get foundCustomer => _foundCustomer;

  bool get iDontKnowPostalCode => _iDontKnowPostalCode;
  //Festa do Caminhoneiro - Posto Valen
  bool get isFestaDoCaminhoneiro => _isFestaDoCaminhoneiro;
  String? get socialNetwork => _socialNetwork;
  String get socialNetworkType => _socialNetworkType;
  String? get truckBrand => _truckBrand;

  // final CustomerAddress _companyAddress = const CustomerAddress(
  //   id: '72025',
  //   postalCode: '65055285',
  //   cityId: '4815',
  //   neighborhoodId: '11',
  //   number: '0',
  //   complement: '0',
  // );

  final Address _companyAddress = const Address(
    postalCode: '65055285',
    streetAddress: StreetAddress(
      id: 72025,
      name: 'GUAJAJARAS',
    ),
    neighborhood: Neighborhood(
      id: 11,
      name: 'TIRIRICAL',
    ),
    city: City(
      id: 4815,
      name: 'São Luís',
      federalUnitId: 31,
      latitude: '0',
      longitude: '0',
    ),
    federalUnit: FederalUnit(
      id: 31,
      name: 'Maranhão',
      initials: 'MA',
    ),
  );

  @override
  Future<void> close() {
    _documentController.dispose();
    return super.close();
  }

  void changeStage(CustomerCreatorStage newStage, {bool animate = true}) {
    emit(CustomerCreatorLoading());
    if (_detailsFormKey.currentState != null) {
      _detailsFormKey.currentState!.validate();
    }
    stage = newStage;
    emit(CustomerCreatorSuccess());
  }

  bool isDocumentValid() {
    return (documentController.text.isNotEmpty &&
        documentController.text.replaceAll(RegExp(r'\D'), '').length >= 11);
  }

  void autoFillDetails() async {
    emit(CustomerCreatorLoading(showLoading: true));

    if (_foundCustomer != null) {
      if (personType == PersonType.physical) {
        _nameController.text = _foundCustomer?.name ?? '';
      } else {
        _nameController.text = _foundCustomer?.corporateName ?? '';
      }
      _emailController.text = _foundCustomer?.email ?? '';
      _phoneController.text = _foundCustomer?.phone != null
          ? UtilBrasilFields.obterTelefone(_foundCustomer!.phone!)
          : '';
      isPublicAgency = _foundCustomer!.isPublicAgency;
      isRuralProducer = _foundCustomer!.isRuralProducer;

      if (_foundCustomer?.address?.postalCode != null) {
        addressComplement = _foundCustomer?.address?.complement;
        addressNumber = _foundCustomer?.address?.number;
        isPostalCodeSet = true;
        postalCode = _foundCustomer?.address?.postalCode;
        postalCodeController.text = UtilBrasilFields.obterCep(postalCode!);
        await searchAddress();
      }
    }

    emit(CustomerCreatorWarning(
      title: 'Cadastro Encontrado',
      message: 'Por favor, verifique os dados',
    ));
  }

  void setCustomerDocument(String document) {
    emit(CustomerCreatorLoading());
    this.document = document;
    emit(CustomerCreatorSuccess());
  }

  void setIsDocumentSet(
    bool isDocumentSet, {
    bool autoFill = false,
    PersonType? enforcePersonType,
  }) async {
    emit(CustomerCreatorLoading());
    this.isDocumentSet = isDocumentSet;

    if (isDocumentSet) {
      setCustomerPersonType(Helpers.sanitizeDocument(document!).length);

      if (enforcePersonType != null && enforcePersonType != personType) {
        emit(CustomerCreatorError(
          title: 'Erro',
          message: 'Tipo de pessoa inválido',
        ));
        isDocumentSet = false;
        return;
      }

      if (autoFill &&
          (getIt<SignInCubit>().userPreferences.userType == UserType.b2b)) {
        final result = await _userExists(
          UserExistParams(
            cgccpf: Helpers.sanitizeDocument(document!),
          ),
        );

        result.fold(
          (failure) {
            // emit(
            //   CustomerCreatorError(
            //     title: Helpers.mapFailureToTitle(failure),
            //     message: Helpers.mapFailureToMessage(failure),
            //   ),
            // );
          },
          (exists) {
            if (exists.message.isNotEmpty) {
              emit(CustomerCreatorWarning(
                title: 'Aviso',
                message: exists.message,
                shouldRedirect: true,
                isSignUp: true,
              ));
            }
          },
        );
      }

      await searchCustomer(autoFill: autoFill);
    }

    if (autoFill) {
      if (foundCustomer != null) {
        autoFillDetails();
      }
    }
  }

  void setIsPostalCodeSet(bool isPostalCodeSet) async {
    emit(CustomerCreatorLoading());
    this.isPostalCodeSet = isPostalCodeSet;
    hasFoundAddress = false;

    if (isPostalCodeSet) {
      await searchAddress();
    }
    emit(CustomerCreatorSuccess());
  }

  void setCustomerEmail(String email) {
    emit(CustomerCreatorLoading());
    this.email = email;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerName(String name) {
    emit(CustomerCreatorLoading());
    this.name = name;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerPhone(String phone) {
    emit(CustomerCreatorLoading());
    this.phone = phone;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerCorporateName(String corporateName) {
    emit(CustomerCreatorLoading());
    this.corporateName = corporateName;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerIsPublicAgency(bool isPublicAgency) {
    emit(CustomerCreatorLoading());
    this.isPublicAgency = isPublicAgency;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerIsRuralProducer(bool isRuralProducer) {
    emit(CustomerCreatorLoading());
    this.isRuralProducer = isRuralProducer;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerPostalCode(String postalCode) {
    emit(CustomerCreatorLoading());
    this.postalCode = postalCode;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerAddressNumber(String addressNumber) {
    emit(CustomerCreatorLoading());
    this.addressNumber = addressNumber;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerAddressComplement(String addressComplement) {
    emit(CustomerCreatorLoading());
    this.addressComplement = addressComplement;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerCityCode(String cityCode) {
    emit(CustomerCreatorLoading());
    this.cityCode = cityCode;
    emit(CustomerCreatorSuccess());
  }

  void setCustomerPersonType(int documentLength) {
    emit(CustomerCreatorLoading());
    log('documentLength: $documentLength');
    personType = documentLength == 11 ? PersonType.physical : PersonType.legal;
    emit(CustomerCreatorSuccess());
  }

  void setAddress({required Address addressToSet}) {
    emit(CustomerCreatorLoading());

    address = addressToSet;

    emit(CustomerCreatorSuccess());
  }

  void updateManualAddress({required Address address}) {
    emit(CustomerCreatorLoading());
    manualAddress = AddressModel.fromEntity(address: address).copyWith(
      postalCode: address.postalCode,
      streetAddress: StreetAddressModel.fromEntity(
        entity: address.streetAddress,
      ),
      neighborhood: NeighborhoodModel.fromEntity(
        entity: address.neighborhood,
      ),
      city: CityModel.fromEntity(
        entity: address.city,
      ),
      federalUnit: FederalUnitModel.fromEntity(
        entity: address.federalUnit,
      ),
    );

    log('manualAddress: $manualAddress');

    _addressFormKey.currentState!.validate();

    emit(CustomerCreatorSuccess());
  }

  Future<void> searchCustomer({
    bool autoFill = false,
  }) async {
    emit(
      CustomerCreatorLoading(),
    );

    if (document == null) {
      emit(CustomerCreatorError(
        title: 'Erro',
        message: 'Documento inválido',
      ));
      return;
    }

    final result = await _searchCustomer(SearchCustomerParams(
        customerDocument: Helpers.sanitizeDocument(document!)));

    result.fold(
      (failure) {
        if (failure is CustomerNotFoundFailure) {
          emit(CustomerCreatorSuccess());
          return;
        }

        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (customer) {
        if (customer.name.isNotEmpty && !autoFill) {
          emit(CustomerCreatorWarning(
            title: 'Cliente já cadastrado',
            message: 'Deseja selecionar o cliente?',
          ));
        }

        _foundCustomer = customer;
      },
    );
  }

  Future<void> searchAddress() async {
    emit(
      CustomerCreatorLoading(
        isDetails: false,
      ),
    );

    if (postalCode == null) {
      emit(CustomerCreatorError(
        title: 'Erro',
        message: 'CEP inválido',
      ));
      return;
    }

    final result = await _getAddressByPostalCode(
      GetAddressByPostalCodeParams(
        postalCode: postalCode!.replaceAll(RegExp(r'\D'), ''),
      ),
    );

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (address) {
        if (address.isNotEmpty && address.length == 1) {
          hasFoundAddress = true;
          setAddress(addressToSet: address.first);
        } else {
          manualAddress =
              AddressModel.fromEntity(address: manualAddress).copyWith(
            postalCode: postalCode,
          );
        }
      },
    );
  }

  Future<Address?> searchAddressByPostalCode({
    required String postalCode,
  }) async {
    emit(
      CustomerCreatorLoading(
        isDetails: false,
      ),
    );

    final result = await _getAddressByPostalCode(
      GetAddressByPostalCodeParams(
        postalCode: postalCode.replaceAll(RegExp(r'\D'), ''),
      ),
    );

    return result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
        return null;
      },
      (address) {
        return address.firstOrNull;
      },
    );
  }

  void onStreetAddressTypeSearch(String query) async {
    emit(CustomerCreatorLoading());

    if (query.isEmpty) {
      emit(CustomerCreatorSuccess());
      return;
    } else {
      _filteredStreetAddresses.clear();

      for (final streetAddressType in _streetAddressTypes) {
        if (streetAddressType.description.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
            streetAddressType.value.toLowerCase().contains(query)) {
          _filteredStreetAddresses.add(streetAddressType);
        }
      }
    }

    emit(CustomerCreatorSuccess());
  }

  void onFederalUnitSearch(String query) async {
    emit(CustomerCreatorLoading());

    if (query.isEmpty) {
      emit(CustomerCreatorSuccess());
      return;
    } else {
      _filteredFederalUnits.clear();

      for (final federalUnit in _federalUnits) {
        if (federalUnit.name.toLowerCase().contains(query.toLowerCase()) ||
            federalUnit.initials.toLowerCase().contains(query.toLowerCase())) {
          _filteredFederalUnits.add(federalUnit);
        }
      }
    }

    emit(CustomerCreatorSuccess());
  }

  void onStreetAddressSearch(String query) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    emit(CustomerCreatorLoading());

    _debounce = Timer(
      const Duration(milliseconds: 250),
      () async {
        final result = await _searchStreetAddress(
          SearchStreetAddressParams(
            query: query,
          ),
        );

        result.fold(
          (failure) {
            emit(
              CustomerCreatorError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (streetAddresses) {
            _streetAddresses.clear();
            _streetAddresses.addAll(streetAddresses);
          },
        );

        emit(CustomerCreatorSuccess());
      },
    );
  }

  void onNeighborhoodSearch(String query) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    emit(CustomerCreatorLoading());

    _debounce = Timer(
      const Duration(milliseconds: 250),
      () async {
        final result = await _searchNeighborhood(
          SearchNeighborhoodParams(
            query: query,
          ),
        );

        result.fold(
          (failure) {
            emit(
              CustomerCreatorError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (neighborhoods) {
            _neighborhoods.clear();
            _neighborhoods.addAll(neighborhoods);
          },
        );

        emit(CustomerCreatorSuccess());
      },
    );
  }

  void onCitySearch(String query) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    emit(CustomerCreatorLoading());

    _debounce = Timer(
      const Duration(milliseconds: 250),
      () async {
        final result = await _searchCity(
          SearchCityParams(
            query: query,
          ),
        );

        result.fold(
          (failure) {
            emit(
              CustomerCreatorError(
                title: Helpers.mapFailureToTitle(failure),
                message: Helpers.mapFailureToMessage(failure),
              ),
            );
          },
          (cities) {
            _cities.clear();
            _cities.addAll(cities);
          },
        );

        emit(CustomerCreatorSuccess());
      },
    );
  }

  Future<void> getStreetAddressTypes() async {
    emit(CustomerCreatorLoading());

    final result = await _getStreetAddressTypes(
      NoParams(),
    );

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (streetAddressTypes) {
        _streetAddressTypes.clear();
        _streetAddressTypes.addAll(streetAddressTypes);
      },
    );

    emit(CustomerCreatorSuccess());
  }

  Future<void> getFederalUnits() async {
    emit(CustomerCreatorLoading());

    final result = await _getFederalUnits(
      NoParams(),
    );

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (federalUnits) {
        _federalUnits.clear();
        _federalUnits.addAll(federalUnits);
      },
    );

    emit(CustomerCreatorSuccess());
  }

  Future<void> saveStreetAddress({
    required String description,
    required String type,
  }) async {
    emit(CustomerCreatorLoading());

    final result = await _createStreetAddress(
      CreateStreetAddressParams(
        description: description,
        type: type,
      ),
    );

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (streetAddress) {
        Address address =
            AddressModel.fromEntity(address: manualAddress).copyWith(
          streetAddress: StreetAddressModel.fromEntity(
            entity: manualAddress.streetAddress,
          ).copyWith(
            id: streetAddress.id,
            type: streetAddress.type,
            name: streetAddress.name,
          ),
        );

        updateManualAddress(address: address);
        emit(CustomerCreatorSuccess());
      },
    );
  }

  Future<void> saveNeighborhood({required String name}) async {
    emit(CustomerCreatorLoading());

    final result = await _createNeighborhood(
      CreateNeighborhoodParams(
        name: name,
      ),
    );

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (neighborhood) {
        Address address =
            AddressModel.fromEntity(address: manualAddress).copyWith(
          neighborhood: NeighborhoodModel.fromEntity(
            entity: manualAddress.neighborhood,
          ).copyWith(
            id: neighborhood.id,
            name: neighborhood.name,
          ),
        );

        updateManualAddress(address: address);
        emit(CustomerCreatorSuccess());
      },
    );
  }

  Future<void> saveCity({
    required String name,
    required String federalUnitId,
  }) async {
    emit(CustomerCreatorLoading());

    final result = await _createCity(
      CreateCityParams(
        name: name,
        federalUnitId: federalUnitId,
      ),
    );

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (city) {
        Address address =
            AddressModel.fromEntity(address: manualAddress).copyWith(
          city: CityModel.fromEntity(
            entity: manualAddress.city,
          ).copyWith(
            id: city.id,
            name: city.name,
            federalUnitId: city.federalUnitId,
            latitude: city.latitude,
            longitude: city.longitude,
          ),
        );

        updateManualAddress(address: address);
        emit(CustomerCreatorSuccess());
      },
    );
  }

  Future<void> saveCustomer({PersonType? personTypeToEnforce}) async {
    emit(CustomerCreatorLoading());

    late final String addressId;
    late final String cityId;
    late final String neighborhoodId;
    late final String postalCode;
    late final String name;
    late final String email;
    late final String phone;

    if (hasFoundAddress && address != null) {
      addressId = address!.streetAddress.id.toString();
      cityId = address!.city.id.toString();
      neighborhoodId = address!.neighborhood.id.toString();
      postalCode = address!.postalCode;
    } else {
      addressId = manualAddress.streetAddress.id.toString();
      cityId = manualAddress.city.id.toString();
      neighborhoodId = manualAddress.neighborhood.id.toString();
      postalCode = manualAddress.postalCode;
    }

    if (_foundCustomer != null) {
      name = _nameController.text;
      corporateName = _nameController.text;
      email = _emailController.text;
      phone = _phoneController.text;
    } else {
      email = this.email!;
      phone = this.phone!;
      if (personType == PersonType.physical) {
        name = this.name ?? corporateName!;
      } else {
        name = corporateName ?? this.name!;
      }
    }

    final Customer customerToSave = Customer(
      id: _foundCustomer?.id ?? 0,
      isCustomer: true,
      active: true,
      document: Helpers.sanitizeDocument(document!),
      email: email,
      name: name,
      corporateName: corporateName!,
      phone: Helpers.sanitizePhone(phone),
      isPublicAgency: isPublicAgency ?? false,
      isRuralProducer: isRuralProducer ?? false,
      personType: personTypeToEnforce?.value ?? personType.value,
      address: CustomerAddress(
        id: int.parse(addressId),
        cityId: int.parse(cityId),
        neighborhoodId: int.parse(neighborhoodId),
        postalCode: Helpers.sanitizePostalCode(postalCode),
        complement: addressComplement,
        number: addressNumber,
      ),
      sellerId: _selectedSeller?.id,
    );

    CustomerLead? customerLead;
    if (_isFestaDoCaminhoneiro) {
      customerLead = CustomerLead.emptyId(
        userId: user!.id!,
        createdAt: DateTime.now(),
        socialNetwork: socialNetwork,
        socialNetworkType: socialNetworkType,
        truckBrand: truckBrand,
      );
    }

    final result = await _createCustomer(
      CreateCustomerParams(
        customer: customerToSave,
        customerLead: customerLead,
      ),
    );

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (customer) {
        emit(CustomerCreatorSuccess(created: true));
      },
    );
  }

  Future<void> updateCustomer({required Customer customer}) async {
    final result = await _createCustomer(
      CreateCustomerParams(
        customer: customer,
      ),
    );

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (customer) {
        emit(CustomerCreatorSuccess(created: true));
      },
    );
  }

  void clearCustomer() async {
    emit(CustomerCreatorLoading());

    // clearFields();
    document = null;
    documentController.clear();
    _sellers.clear();
    _selectedSeller = null;
    _sellerController.clear();

    final result = await _deleteCustomer(NoParams());

    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (_) {
        emit(CustomerCreatorSuccess());
      },
    );
  }

  bool validateForms() {
    _documentFormKey.currentState!.validate();
    _detailsFormKey.currentState!.validate();
    if (!_iDontKnowPostalCode) {
      _postalCodeFormKey.currentState!.validate();
      _addressFormKey.currentState!.validate();

      return _documentFormKey.currentState!.validate() &&
          _detailsFormKey.currentState!.validate() &&
          _postalCodeFormKey.currentState!.validate() &&
          _addressFormKey.currentState!.validate();
    }

    return _documentFormKey.currentState!.validate() &&
        _detailsFormKey.currentState!.validate();
  }

  void clearCustomerAddress() {
    emit(CustomerCreatorLoading());
    postalCode = null;
    _postalCodeController.clear();
    address = null;
    manualAddress = const Address.empty();
    hasFoundAddress = false;
    isPostalCodeSet = false;
    emit(CustomerCreatorSuccess());
  }

  void clearFields() {
    emit(CustomerCreatorLoading());
    email = null;
    name = null;
    corporateName = null;
    phone = null;
    isPublicAgency = false;
    isRuralProducer = false;
    postalCode = null;
    cityCode = null;
    personType = PersonType.physical;
    documentController.clear();
    postalCodeController.clear();
    document = null;
    addressNumber = null;
    addressComplement = null;
    isDocumentSet = false;
    isPostalCodeSet = false;
    address = null;
    manualAddress = const Address.empty();
    hasFoundAddress = false;
    _iDontKnowPostalCode = false;
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _foundCustomer = null;
    _sellers.clear();
    _selectedSeller = null;
    _sellerController.clear();

    // Festa do Caminhoneiro - Posto Valen
    _isFestaDoCaminhoneiro = false;
    _socialNetwork = null;
    _socialNetworkType = 'Instagram';
    _truckBrand = null;
    emit(CustomerCreatorSuccess());
  }

  // Festas do Caminhoneiro - Posto Valen
  void setIsFestaDoCaminhoneiro(bool isFestaDoCaminhoneiro) {
    emit(CustomerCreatorLoading());
    _isFestaDoCaminhoneiro = isFestaDoCaminhoneiro;
    emit(CustomerCreatorSuccess());
  }

  void setSocialNetwork(String socialNetwork) {
    emit(CustomerCreatorLoading());
    _socialNetwork = socialNetwork;
    emit(CustomerCreatorSuccess());
  }

  void setSocialNetworkType(String socialNetworkType) {
    emit(CustomerCreatorLoading());
    _socialNetworkType = socialNetworkType;
    emit(CustomerCreatorSuccess());
  }

  void setTruckBrand(String truckBrand) {
    emit(CustomerCreatorLoading());
    _truckBrand = truckBrand;
    emit(CustomerCreatorSuccess());
  }

  void setIDontKnowPostalCode(bool iDontKnowPostalCode) {
    emit(CustomerCreatorLoading());
    _iDontKnowPostalCode = iDontKnowPostalCode;

    clearCustomerAddress();
    if (iDontKnowPostalCode) {
      isPostalCodeSet = true;
      hasFoundAddress = true;
      address = _companyAddress;
    } else {
      isPostalCodeSet = false;
      hasFoundAddress = false;
      address = null;
    }
    emit(CustomerCreatorSuccess());
  }

  Future<List<Seller>> searchSellers({String? query}) async {
    final sanitizedQuery = query?.toLowerCase();

    if (_sellers.isEmpty) {
      await _loadSellers();
      // await Future.delayed(const Duration(milliseconds: 850));
      // _sellers.addAll([
      //   const Seller(id: 0, name: 'João'),
      //   const Seller(id: 1, name: 'Maria'),
      //   const Seller(id: 2, name: 'José'),
      //   const Seller(id: 3, name: 'Pedro'),
      //   const Seller(id: 4, name: 'Ana'),
      //   const Seller(id: 5, name: 'Carlos'),
      //   const Seller(id: 6, name: 'Mariana'),
      //   const Seller(id: 7, name: 'Antônio'),
      //   const Seller(id: 8, name: 'Francisco'),
      //   const Seller(id: 9, name: 'Paula'),
      //   const Seller(id: 10, name: 'Ricardo'),
      //   const Seller(id: 11, name: 'Roberto'),
      //   const Seller(id: 12, name: 'Rafael'),
      //   const Seller(id: 13, name: 'Rafaela'),
      // ]);
    }

    return _sellers.where((seller) {
      return seller.name.toLowerCase().contains(sanitizedQuery ?? '') ||
          seller.id.toString().contains(sanitizedQuery ?? '');
    }).toList();
  }

  Future<void> _loadSellers() async {
    if (user?.company == null) {
      emit(CustomerCreatorError(
        title: 'Erro',
        message: 'Usuário não possui empresa',
      ));
      return;
    }

    final result = await _getSellersByCompany(
      GetSellersByCompanyParams(
        companyId: user!.company!.id.toString(),
      ),
    );
    result.fold(
      (failure) {
        emit(
          CustomerCreatorError(
            title: Helpers.mapFailureToTitle(failure),
            message: Helpers.mapFailureToMessage(failure),
          ),
        );
      },
      (sellers) {
        _sellers.clear();
        _sellers.addAll(sellers);
      },
    );
  }

  void setSelectedSeller(Seller? seller) {
    emit(CustomerCreatorLoading());
    _selectedSeller = seller;
    _sellerController.text = seller?.name ?? '';
    emit(CustomerCreatorSuccess());
  }
}
