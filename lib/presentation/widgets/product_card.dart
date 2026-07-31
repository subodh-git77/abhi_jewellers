import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/theme/app_theme.dart';

class ProductCard extends StatelessWidget {
  final String image;
  final String name;
  final double price;

  final bool isAvailable;

  final VoidCallback onAddToCart;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.image,
    required this.name,
    required this.price,
    required this.onAddToCart,
    this.onTap,
    this.isAvailable = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        decoration: BoxDecoration(
          color: const Color(
            0xFF141414,
          ),

          borderRadius:
              BorderRadius.circular(
            22,
          ),

          border: Border.all(
            color: Colors.white
                .withOpacity(.05),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(.35),
              blurRadius: 15,
              offset:
                  const Offset(
                0,
                6,
              ),
            )
          ],
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,

          children: [

            Expanded(
              flex: 6,

              child: Stack(
                children: [

                  ClipRRect(
                    borderRadius:
                        const BorderRadius
                            .vertical(
                      top: Radius.circular(
                        22,
                      ),
                    ),

                    child:
                        CachedNetworkImage(
                      imageUrl:
                          image,

                      width:
                          double.infinity,

                      fit:
                          BoxFit.cover,

                      placeholder:
                          (
                        context,
                        url,
                      ) {
                        return Container(
                          color:
                              const Color(
                            0xFF1A1A1A,
                          ),

                          child:
                              const Center(
                            child:
                                CircularProgressIndicator(),
                          ),
                        );
                      },

                      errorWidget:
                          (
                        context,
                        url,
                        error,
                      ) {
                        return Container(
                          color:
                              const Color(
                            0xFF1A1A1A,
                          ),

                          child:
                              const Center(
                            child:
                                Icon(
                              Icons
                                  .diamond_outlined,
                              size:
                                  45,
                              color:
                                  Colors.grey,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  if (!isAvailable)
                    Positioned(
                      top: 10,
                      right: 10,

                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal:
                              12,
                          vertical:
                              6,
                        ),

                        decoration:
                            BoxDecoration(
                          color:
                              Colors.red,

                          borderRadius:
                              BorderRadius.circular(
                            30,
                          ),
                        ),

                        child:
                            const Text(
                          "Out Of Stock",
                          style:
                              TextStyle(
                            color:
                                Colors.white,
                            fontSize:
                                11,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              flex: 4,

              child: Padding(
                padding:
                    const EdgeInsets.all(
                  12,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    Text(
                      name,

                      maxLines:
                          2,

                      overflow:
                          TextOverflow
                              .ellipsis,

                      style:
                          TextStyle(
                        fontSize:
                            14,
                        fontWeight:
                            FontWeight.w600,
                        color:
                            isAvailable
                                ? Colors.white
                                : Colors.grey,
                      ),
                    ),

                    const SizedBox(
                      height: 6,
                    ),

                    Text(
                      "₹${price.toStringAsFixed(0)}",

                      style:
                          TextStyle(
                        color:
                            AppTheme.gold,
                        fontSize:
                            18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const Spacer(),

                    SizedBox(
                      width:
                          double.infinity,

                      child:
                          ElevatedButton.icon(
                        onPressed:
                            isAvailable
                                ? onAddToCart
                                : null,

                        icon:
                            const Icon(
                          Icons
                              .shopping_cart_outlined,
                          size:
                              18,
                        ),

                        label:
                            Text(
                          isAvailable
                              ? "Add"
                              : "Unavailable",
                        ),

                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              isAvailable
                                  ? AppTheme
                                      .gold
                                  : Colors
                                      .grey,

                          foregroundColor:
                              Colors.black,

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              12,
                            ),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
