import 'package:brasil_fields/brasil_fields.dart';
import 'package:brazil_license_plate_drawing/brazil_license_plate_drawing.dart';
import 'package:flutter/material.dart';

class PlateColorSet {
  final Color borderColor;
  final Color lettersCollor;
  final Color backgroundColor;
  const PlateColorSet(
      {required this.backgroundColor,
      required this.borderColor,
      required this.lettersCollor});
}

enum LicensePlateType {
  mercosul,
  brazil,
}

class LicensePlate extends StatefulWidget {
  final double? width;
  final double? height;
  final BrazilPlateCategory category;
  final String countryText;
  final String countryAcronymLetters;
  final String countryFlagAsset;
  final String mercosulLogoAsset;
  final TextEditingController? controller;
  final Function(String value)? onSubmitted;
  final LicensePlateType type;
  final String brazilLocality;

  const LicensePlate({
    super.key,
    this.width,
    this.height,
    this.category = BrazilPlateCategory.PARTICULAR,
    this.countryText = 'BRASIL',
    this.countryAcronymLetters = 'BR',
    this.countryFlagAsset = 'assets/images/brazil.png',
    this.mercosulLogoAsset = 'assets/images/merco.png',
    this.controller,
    this.onSubmitted,
    this.type = LicensePlateType.mercosul,
    this.brazilLocality = 'BRASIL',
  });

  @override
  // ignore: library_private_types_in_public_api
  _LicensePlateState createState() => _LicensePlateState();
}

class _LicensePlateState extends State<LicensePlate> {
  late final TextEditingController _controller;

  static const double _heightRelation = 235 / 724;
  static const double _leftBorderRelation = 15 / 724;
  static const double _rightBorderRelation = 13 / 724;
  static const double _verticalBorderRelation = 14 / 235;
  static const double _localityContainerHeightRelation = 55 / 235;
  static const double _localityContainerLettersRelation = 28 / 235;
  static const double _lettersHeightRelation = 130 / 235;
  static const double _defaultWidth = 300;

  static const double _localityContainerWidthRelation = 974 / 1231;
  static const double _lettersBorderTop = 15 / 400;

  static const String _brazilPlateFontFamily = 'Mandatory';

  static final Map<BrazilPlateCategory, PlateColorSet> _mercosulColorSets = {
    BrazilPlateCategory.COMMERCIAL: const PlateColorSet(
        backgroundColor: Colors.white,
        borderColor: Colors.red,
        lettersCollor: Colors.red),
    BrazilPlateCategory.PARTICULAR: const PlateColorSet(
        backgroundColor: Colors.white,
        borderColor: Colors.black,
        lettersCollor: Colors.black),
  };

  static final Map<BrazilPlateCategory, PlateColorSet> _brazilColorSets = {
    BrazilPlateCategory.COMMERCIAL: PlateColorSet(
        backgroundColor: Colors.red[700]!,
        borderColor: Colors.red[900]!,
        lettersCollor: Colors.white),
    BrazilPlateCategory.PARTICULAR: PlateColorSet(
        backgroundColor: Colors.grey[400]!,
        borderColor: Colors.grey,
        lettersCollor: Colors.black),
  };

  double get realWidth {
    if (widget.width != null) {
      return widget.width!;
    } else {
      if (widget.height == null) {
        return _defaultWidth;
      } else {
        return widget.height! * 1 / _heightRelation;
      }
    }
  }

  double get realHeight {
    if (widget.height != null) {
      return widget.height!;
    } else {
      return realWidth * _heightRelation;
    }
  }

  LicensePlateType currentType = LicensePlateType.mercosul;

  @override
  void initState() {
    _controller = widget.controller ?? TextEditingController();
    super.initState();
  }

  void changeType() {
    setState(() {
      currentType = currentType == LicensePlateType.mercosul
          ? LicensePlateType.brazil
          : LicensePlateType.mercosul;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _mercosul();
    // return DefaultTabController(
    //   length: 2,
    //   child: SizedBox(
    //     width: realWidth,
    //     height: realHeight + 35,
    //     child: Scaffold(
    //       backgroundColor: Colors.transparent,
    //       resizeToAvoidBottomInset: false,
    //       appBar: const TabBar(
    //         padding: EdgeInsets.all(0),
    //         labelPadding: EdgeInsets.all(0),
    //         indicatorPadding: EdgeInsets.all(0),
    //         tabs: [
    //           Tab(
    //             height: 30,
    //             text: 'Mercosul',
    //           ),
    //           Tab(
    //             height: 30,
    //             text: 'Brasil',
    //           ),
    //         ],
    //       ),
    //       body: TabBarView(
    //         children: [
    //           _mercosul(),
    //           _brazil(),
    //         ],
    //       ),
    //     ),
    //   ),
    // );
  }

  Widget _mercosul() {
    return _mercosulExternalWrapper(
      child: _mercosulInternalWrapper(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _mercosulCountryTopBar(),
            _mercosulCharactersContent(),
          ],
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _brazil() {
    return _brazilExternalWrapper(
        child: _brazilInternalWrapper(child: _brazilCharactersContent()));
  }

  Widget _mercosulExternalWrapper({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15 * (realWidth / 500)),
        color: _mercosulColorSets[widget.category]?.borderColor,
      ),
      width: realWidth,
      height: realHeight,
      padding: EdgeInsets.fromLTRB(
          realWidth * _leftBorderRelation,
          realHeight * _verticalBorderRelation,
          realWidth * _rightBorderRelation,
          realHeight * _verticalBorderRelation),
      child: child,
    );
  }

  Widget _mercosulInternalWrapper({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: _mercosulColorSets[widget.category]?.backgroundColor,
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -10 * (realWidth / 1000),
            left: 0,
            child: Text(widget.countryAcronymLetters.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 50 * (realWidth / 1000),
                )),
          ),
          child,
        ],
      ),
    );
  }

  Widget _mercosulCountryTopBar() {
    final double flagBorderRadius = 3 * (realWidth / 500);
    final double flagPadding = 2 * (realWidth / 500);
    return Container(
        width: double.infinity,
        height: realHeight * _localityContainerHeightRelation,
        decoration: const BoxDecoration(
          color: Color(0xFF003399),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 5 * (realWidth / 500),
              child: Container(
                color: Colors.transparent,
                height: realHeight * _localityContainerHeightRelation * 0.8,
                child: Image.asset(widget.mercosulLogoAsset,
                    package: 'brazil_license_plate_drawing',
                    color: const Color(0xFF003399),
                    colorBlendMode: BlendMode.lighten),
              ),
            ),
            Text(
              widget.countryText.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                  height: 1.9,
                  fontSize: realHeight * _localityContainerLettersRelation,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            Positioned(
              right: 5 * (realWidth / 500),
              child: Container(
                height: realHeight * _localityContainerHeightRelation * 0.8,
                padding: EdgeInsets.all(flagPadding),
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(flagBorderRadius),
                ),
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(flagBorderRadius),
                  ),
                  child: Image.asset(
                    widget.countryFlagAsset,
                    package: 'brazil_license_plate_drawing',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            )
          ],
        ));
  }

  Widget _mercosulCharactersContent() {
    return SizedBox(
      height: realHeight * _lettersHeightRelation,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _mercosulGetPlateChars(),
        ],
      ),
    );
  }

  Widget _mercosulGetPlateChars() {
    return Expanded(
      child: TextField(
        controller: _controller,
        onSubmitted: widget.onSubmitted,
        inputFormatters: [
          PlacaVeiculoInputFormatter(),
        ],
        style: TextStyle(
          fontSize: realHeight * _lettersHeightRelation - 10,
          letterSpacing: 2 * (realHeight * _lettersHeightRelation / 98),
          fontFamily: 'fe',
          package: 'brazil_license_plate_drawing',
          color: _mercosulColorSets[widget.category]?.lettersCollor,
        ),
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintStyle: TextStyle(
            fontSize: realHeight * _lettersHeightRelation - 10,
            height: 1,
            letterSpacing: 2 * (realHeight * _lettersHeightRelation / 98),
            fontFamily: 'fe',
            package: 'brazil_license_plate_drawing',
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          hintText: 'ABC-1D23',
        ),
      ),
    );
  }

  /// Draws the outer borders.
  Widget _brazilExternalWrapper({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15 * (realWidth / 500)),
        color: _brazilColorSets[widget.category]?.borderColor,
      ),
      width: realWidth,
      height: realHeight,
      padding: EdgeInsets.fromLTRB(
          realWidth * _leftBorderRelation,
          realHeight * _verticalBorderRelation,
          realWidth * _rightBorderRelation,
          realHeight * _verticalBorderRelation),
      child: _brazilInternalWrapper(child: _brazilCharactersContent()),
    );
  }

  /// Draws the inner content wrapper and places the two letter acronym
  /// in the bottom left corner.
  Widget _brazilInternalWrapper({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: _brazilColorSets[widget.category]?.backgroundColor,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [..._brazilCountryTopBar(), child],
      ),
    );
  }

  /// Draws the header which contains the country name and flags.
  List<Widget> _brazilCountryTopBar() {
    return [
      SizedBox(
        height: 10 * (realWidth / 1000),
      ),
      Container(
          width: realWidth * _localityContainerWidthRelation,
          height: realHeight * _localityContainerHeightRelation,
          decoration: BoxDecoration(border: Border.all()),
          child: Text(
            widget.brazilLocality.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
                height: 1.4,
                shadows: [
                  Shadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 2 * (realWidth / 1000),
                      offset: Offset(
                          2 * (realWidth / 1000), 2 * (realWidth / 1000)))
                ],
                fontSize: realHeight * _localityContainerLettersRelation,
                fontFamily: _brazilPlateFontFamily,
                package: 'brazil_license_plate_drawing',
                color: _brazilColorSets[widget.category]?.lettersCollor),
          )),
      SizedBox(
        height: realHeight * _lettersBorderTop,
      )
    ];
  }

  /// Draws the area in which will be printed the main license plate characters.
  Widget _brazilCharactersContent() {
    return SizedBox(
      height: realHeight * _lettersHeightRelation,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _brazilGetPlateChars(fontSize: realHeight * _lettersHeightRelation),
        ],
      ),
    );
  }

  /// Styles the main license plate characters
  Widget _brazilGetPlateChars({
    double fontSize = 40,
  }) {
    return Expanded(
      child: TextField(
        controller: _controller,
        onSubmitted: widget.onSubmitted,
        inputFormatters: [
          // if(isDigits)
          PlacaVeiculoInputFormatter()
        ],
        decoration: InputDecoration(
          border: InputBorder.none,
          hintStyle: TextStyle(
            fontSize: realHeight * _lettersHeightRelation,
            height: 1,
            letterSpacing: 2 * (realHeight * _lettersHeightRelation / 98),
            fontFamily: _brazilPlateFontFamily,
            package: 'brazil_license_plate_drawing',
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          hintText: 'ABC-1234',
        ),
        style: TextStyle(
            height: 1.03,
            fontSize: fontSize * 1.1,
            letterSpacing: 4 * (fontSize / 98),
            fontFamily: _brazilPlateFontFamily,
            package: 'brazil_license_plate_drawing',
            color: _brazilColorSets[widget.category]?.lettersCollor,
            shadows: [
              Shadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 2 * (fontSize / 98),
                  offset: Offset(2 * (fontSize / 98), 2 * (fontSize / 98)))
            ]),
        textAlign: TextAlign.center,
      ),
    );
  }
}
